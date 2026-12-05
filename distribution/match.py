#!/usr/bin/env python3
"""Rank where one artwork should be shown: communities, collectors/institutions, and the gaps to research.

Usage: python3 repo/distribution/match.py <artwork.json> [--top 10]   (shape: repo/distribution/artwork.example.json)
Reads data/distribution/distribution.db (run repo/distribution/build_db.py first). Writes nothing; prints a match report.
Score = sum over shared tags of (artwork weight x target weight), +1 if the target is in a target region,
+1 if the organization states a Black-art focus, -2 if a community's promo policy is 'no_promo'.
Every result is a PROPOSAL: the outreach agents draft, a human approves (repo/playbook/distribution/README.md).
"""
import argparse, json, pathlib, sqlite3

import os
ROOT = pathlib.Path(__file__).resolve().parent
WS = pathlib.Path(os.environ.get("BOT_HOME", ROOT.parent.parent))
PLATFORM_QUERIES = [
    ("reddit", "site:reddit.com/r {term}"),
    ("facebook", "\"{term}\" fan group facebook"),
    ("discord", "\"{term}\" discord server"),
    ("forum", "\"{term}\" fan forum"),
    ("instagram", "#{tag} fan page instagram"),
]

def main():
    ap = argparse.ArgumentParser(); ap.add_argument("artwork"); ap.add_argument("--top", type=int, default=10)
    a = ap.parse_args()
    art = json.load(open(a.artwork))
    con = sqlite3.connect(WS / "data" / "distribution" / "distribution.db")
    tagid = {(f, v): i for i, f, v in con.execute("SELECT id, facet, value FROM tag")}
    want, missing = {}, []
    for facet, vals in art["tags"].items():
        for v, w in vals.items():
            if (facet, v) in tagid: want[tagid[(facet, v)]] = w
            else: missing.append((facet, v, w))
    regions = set(art.get("target_regions", []))
    label = {i: f"{f}:{v}" for (f, v), i in tagid.items()}

    def rank(kind):
        tbl, col = ("community_tag", "community_id") if kind == "community" else ("organization_tag", "organization_id")
        rows = {}
        for rid, tid, w in con.execute(f"SELECT {col}, tag_id, weight FROM {tbl}"):
            if tid in want:
                rows.setdefault(rid, [0.0, []]); rows[rid][0] += want[tid] * w; rows[rid][1].append(label[tid])
        out = []
        for rid, (s, why) in rows.items():
            if kind == "community":
                name, url, region, policy, platform = con.execute("SELECT name,url,region,promo_policy,platform FROM community WHERE id=?", (rid,)).fetchone()
                if region in regions or region == "global": s += 1; why.append(f"region:{region}")
                if policy == "no_promo": s -= 2
                out.append((s, name, platform, region, policy, url, why))
            else:
                name, typ, region, focus, contact, ind = con.execute("SELECT name,type,region,black_art_focus,public_contact_route,is_individual FROM organization WHERE id=?", (rid,)).fetchone()
                if region in regions: s += 1; why.append(f"region:{region}")
                if (focus or "").startswith("yes"): s += 1; why.append("states Black-art focus")
                out.append((s, name, typ, region, "individual" if ind else "org", contact or "no public route", why))
        return sorted(out, key=lambda r: -r[0])

    print(f"# Match report: {art['title']}\n")
    if art.get("subject_people"):
        print(f"! Real people depicted: {', '.join(art['subject_people'])}. Likeness review required before prints, merch or name-led marketing (repo/playbook/distribution/likeness-and-rights.md).\n")
    print(f"## Communities (top {a.top} of {len(rank('community'))} with any overlap)")
    for s, name, platform, region, policy, url, why in rank("community")[:a.top]:
        print(f"{s:5.1f}  {name}  [{platform}; {region}; promo={policy}]\n       {url}\n       why: {', '.join(sorted(set(why)))}")
    orgs = rank("org")
    for reg in sorted(regions):
        sub = [r for r in orgs if r[3] == reg][:a.top]
        print(f"\n## Collectors and institutions: {reg.upper()} (top {len(sub)})")
        for s, name, typ, region, kind, contact, why in sub:
            print(f"{s:5.1f}  {name}  [{typ}; {kind}]  route: {contact[:70]}\n       why: {', '.join(sorted(set(why)))}")
    print("\n## Gaps: tags with no target in the database (Community Mapper research tasks)")
    if not missing: print("none")
    for facet, v, w in missing:
        terms = art.get("community_search_terms", {}).get(v, [v])
        print(f"- {facet}:{v} (weight {w}) has no communities or collectors. Research queries:")
        for platform, q in PLATFORM_QUERIES:
            print(f"    {platform:9} " + q.format(term=terms[0], tag=terms[0].lower().replace(' ', '')))
        if len(terms) > 1: print(f"    also search: {', '.join(terms[1:])}")
        print("    For each hit, record: url, platform, size, activity, the group's own rule on selling/self-promo (quote), access. Do not join, post or DM until approved.")

if __name__ == "__main__":
    main()
