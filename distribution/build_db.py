#!/usr/bin/env python3
"""Build data/distribution/distribution.db from repo/distribution/schema.sql and tags.csv, plus the owner's private
seed CSVs in data/distribution/seed/ (communities.csv, collectors.csv) and data/distribution/communities-added.csv.

The DB is a build artifact (gitignored); the CSVs are the source of truth until a hosted store is chosen.
Tagging is deterministic keyword matching against data/tags.csv synonyms; agents add tags by hand or by
model later, but this gives every seeded row a starting tag set.
"""
import csv, json, pathlib, re, sqlite3

import os
ROOT = pathlib.Path(__file__).resolve().parent            # repo/distribution: schema.sql, tags.csv
WS = pathlib.Path(os.environ.get("BOT_HOME", ROOT.parent.parent))
DATA = WS / "data" / "distribution"                      # private: seed/*.csv, communities-added.csv, the DB
DB = DATA / "distribution.db"

def load_tags(con):
    tags = []
    for r in csv.DictReader(open(DATA / "tags.csv" if (DATA / "tags.csv").exists() else ROOT / "tags.csv", encoding="utf-8")):
        cur = con.execute("INSERT OR IGNORE INTO tag(facet,value,label) VALUES(?,?,?)", (r["facet"], r["value"], r["label"]))
        tid = con.execute("SELECT id FROM tag WHERE facet=? AND value=?", (r["facet"], r["value"])).fetchone()[0]
        for p in [s.strip().lower() for s in r["synonyms"].split("|") if s.strip()]:
            con.execute("INSERT OR IGNORE INTO tag_synonym(tag_id,phrase) VALUES(?,?)", (tid, p))
            tags.append((tid, r["facet"], p))
    return tags

def tag_text(text, tags):
    t = " " + re.sub(r"\s+", " ", (text or "").lower()) + " "
    hits = {}
    for tid, facet, phrase in tags:
        if facet == "region" and len(phrase) <= 3:
            continue  # short region codes are set from the region column, not free text
        if re.search(r"(?<![a-z])" + re.escape(phrase) + r"(?![a-z])", t):
            hits[tid] = 1.0
    return hits

def region_code(s):
    s = (s or "").lower()
    if "australia" in s or s.strip() == "au": return "au"
    if "uk" in s.split() or "united kingdom" in s or s.startswith("uk") : return "uk"
    if s.startswith("us") or "united states" in s or " fl" in s: return "us"
    if "global" in s: return "global"
    return s.strip() or None

def main():
    DATA.mkdir(parents=True, exist_ok=True)
    if DB.exists(): DB.unlink()
    con = sqlite3.connect(DB)
    con.executescript(open(ROOT / "schema.sql").read())
    tags = load_tags(con)
    reg = {v: i for i, v in con.execute("SELECT id, value FROM tag WHERE facet='region'")}
    reg = {v: k for k, v in reg.items()}

    def add_tags(table, col, rid, text, region):
        hits = tag_text(text, tags)
        if region in reg: hits[reg[region]] = 1.0
        for tid, w in hits.items():
            con.execute(f"INSERT OR IGNORE INTO {table}({col},tag_id,weight) VALUES(?,?,?)", (rid, tid, w))

    def promo_policy(q):
        q = (q or "").lower()
        if not q or "not readable" in q: return "unknown"
        if re.search(r"no (self[- ]?)?promo|no selling|no sales|not allowed|prohibited|no advertis", q): return "no_promo"
        if re.search(r"thread|megathread|saturday|weekly|designated", q): return "promo_thread_only"
        if re.search(r"credit|share|original|showcase|submit|sell", q): return "allowed_with_limits"
        return "unknown"

    n = 0
    for r in (csv.DictReader(open(DATA / "seed/communities.csv", encoding="utf-8")) if (DATA / "seed/communities.csv").exists() else []):
        region = region_code(r.get("region"))
        cur = con.execute("""INSERT OR IGNORE INTO community(name,url,platform,region,approx_size,activity_level,access,
            rules_quote,rules_source,promo_policy,conversation_angle,evidence_url,checked_at,provenance)
            VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?,?)""",
            (r["name"], r["url"], r.get("platform"), region, r.get("approx_size"), r.get("activity_level"), r.get("access"),
             r.get("participation_rules_quote"), r.get("rules_source"), promo_policy(r.get("participation_rules_quote")),
             r.get("conversation_angle"), r["url"], None, r.get("provenance")))
        if cur.rowcount:
            n += 1
            text = " ".join(r.get(k, "") or "" for k in ("name", "platform", "bucket", "region", "conversation_angle", "participation_rules_quote", "activity_level"))
            add_tags("community_tag", "community_id", cur.lastrowid, text, region)
    # Hand- or agent-researched communities with explicit facet:value tags (the Community Mapper's output).
    added = DATA / "communities-added.csv"
    if added.exists():
        for r in csv.DictReader(open(added, encoding="utf-8")):
            cur = con.execute("""INSERT OR IGNORE INTO community(name,url,platform,region,approx_size,activity_level,access,
                rules_quote,rules_source,promo_policy,conversation_angle,evidence_url,checked_at,provenance)
                VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?,?)""",
                (r["name"], r["url"], r["platform"], r["region"], r["approx_size"], r["activity_level"], r["access"],
                 r["participation_rules_quote"], r["rules_source"], r["promo_policy"] or "unknown", r["conversation_angle"],
                 r["evidence_url"], r["checked_at"], r["provenance"]))
            if not cur.rowcount: continue
            n += 1
            for ft in [t for t in r["tags"].split("|") if ":" in t]:
                facet, value = ft.split(":", 1)
                con.execute("INSERT OR IGNORE INTO tag(facet,value,label) VALUES(?,?,?)", (facet, value, value))
                tid = con.execute("SELECT id FROM tag WHERE facet=? AND value=?", (facet, value)).fetchone()[0]
                con.execute("INSERT OR IGNORE INTO community_tag(community_id,tag_id,weight) VALUES(?,?,1.0)", (cur.lastrowid, tid))
    m = 0
    for r in (csv.DictReader(open(DATA / "seed/collectors.csv", encoding="utf-8")) if (DATA / "seed/collectors.csv").exists() else []):
        region = region_code(r.get("region"))
        typ = (r.get("type") or "").lower()
        is_ind = 1 if typ.startswith("individual") else 0
        cur = con.execute("""INSERT OR IGNORE INTO organization(name,type,region,city,what_they_collect,black_art_focus,black_art_basis,
            public_contact_route,is_individual,fit_score,evidence_url,evidence_date,provenance) VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?)""",
            (r["name"], r.get("type"), region, r.get("city"), r.get("what_they_collect"), (r.get("black_art_focus") or "").lower(),
             r.get("black_art_basis"), r.get("public_contact_route"), is_ind, int(r["fit_score"]) if (r.get("fit_score") or "").isdigit() else None,
             r.get("evidence_url"), r.get("evidence_date"), r.get("provenance")))
        if cur.rowcount:
            m += 1
            text = " ".join(r.get(k, "") or "" for k in ("name", "type", "city", "what_they_collect", "black_art_basis", "fit_reasons", "notes"))
            if (r.get("black_art_focus") or "").lower().startswith("yes"):
                text += " african american"
            add_tags("organization_tag", "organization_id", cur.lastrowid, text, region)
    con.commit()
    print(f"built {DB}: {n} communities, {m} organizations, "
          f"{con.execute('select count(*) from tag').fetchone()[0]} tags, "
          f"{con.execute('select count(*) from community_tag').fetchone()[0] + con.execute('select count(*) from organization_tag').fetchone()[0]} tag links")
    print("promo_policy:", dict(con.execute("select promo_policy, count(*) from community group by 1").fetchall()))

if __name__ == "__main__":
    main()
