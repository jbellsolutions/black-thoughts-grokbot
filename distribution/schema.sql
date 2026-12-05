-- Black Thoughts distribution database (SQLite first; the same shape ports to Postgres/Supabase or GHL custom objects).
-- Requirement-first: every row that drives outreach carries evidence (URL + checked date) and a status;
-- nothing leaves the building without a row in `approval`; suppression always wins.

PRAGMA foreign_keys = ON;

-- ---------- shared vocabulary ----------
-- One tag vocabulary is used for artworks, communities, collectors and opportunities, so matching is a join.
-- facet: subject_person | theme | genre | medium | culture | era | place | audience | price_band | region | institution_type
CREATE TABLE IF NOT EXISTS tag (
  id        INTEGER PRIMARY KEY,
  facet     TEXT NOT NULL,
  value     TEXT NOT NULL,              -- lower-case slug, e.g. 'jazz', 'portrait', 'uk'
  label     TEXT,
  UNIQUE (facet, value)
);
CREATE TABLE IF NOT EXISTS tag_synonym (  -- how text maps to a tag (used by the tagger)
  tag_id    INTEGER NOT NULL REFERENCES tag(id),
  phrase    TEXT NOT NULL,
  UNIQUE (tag_id, phrase)
);

-- ---------- supply: artists and works ----------
CREATE TABLE IF NOT EXISTS artist (
  id              INTEGER PRIMARY KEY,
  name            TEXT NOT NULL,
  public_name     TEXT,                 -- what we publish (may differ)
  region          TEXT,                 -- us | uk | au | other
  city            TEXT,
  self_description TEXT,                -- identity/heritage ONLY as the artist states it; never inferred
  portfolio_url   TEXT,
  instagram       TEXT,
  status          TEXT NOT NULL DEFAULT 'prospect', -- prospect | reviewing | signed | declined | paused
  score_total     INTEGER,              -- from playbooks/artist-scoring.md rubric (0-100)
  score_detail    TEXT,                 -- JSON: {craft, consistency, story, output, market_signal, professionalism}
  agreement       TEXT,                 -- consignment | representation | license | none
  agreement_url   TEXT,                 -- signed contract (private storage path)
  split_artist_pct REAL,                -- artist share of the sale price
  resale_share_pct REAL,                -- voluntary resale share (contract term, not a security)
  source          TEXT,                 -- how we found them (event, submission, referral, research)
  evidence_url    TEXT,
  created_at      TEXT DEFAULT (datetime('now')),
  updated_at      TEXT
);

CREATE TABLE IF NOT EXISTS artwork (
  id              INTEGER PRIMARY KEY,
  artist_id       INTEGER REFERENCES artist(id),
  title           TEXT NOT NULL,
  year            INTEGER,
  medium          TEXT,
  width_in        REAL, height_in REAL, depth_in REAL,
  kind            TEXT NOT NULL DEFAULT 'original', -- original | edition | print_on_demand
  edition_size    INTEGER,
  price_usd       REAL,
  status          TEXT NOT NULL DEFAULT 'intake', -- intake | listed | on_hold | placed | sold | returned
  location        TEXT,                 -- shop | artist | in_transit | consignee:<name>
  story           TEXT,                 -- the history/context paragraph used in every listing
  subject_people  TEXT,                 -- real people depicted (triggers likeness review)
  source_image_rights TEXT,             -- own_photo | licensed | public_domain | unknown (unknown blocks prints)
  likeness_review TEXT DEFAULT 'n/a',   -- n/a | needed | cleared_original_only | cleared_prints | blocked
  coa_id          TEXT,                 -- certificate of authenticity number
  image_url       TEXT,
  store_url       TEXT,
  created_at      TEXT DEFAULT (datetime('now'))
);
CREATE TABLE IF NOT EXISTS artwork_tag (
  artwork_id INTEGER NOT NULL REFERENCES artwork(id),
  tag_id     INTEGER NOT NULL REFERENCES tag(id),
  weight     REAL NOT NULL DEFAULT 1.0,  -- 2.0 = defining (e.g. the person depicted), 1.0 = present
  PRIMARY KEY (artwork_id, tag_id)
);

-- ---------- demand: where buyers are ----------
CREATE TABLE IF NOT EXISTS community (
  id              INTEGER PRIMARY KEY,
  name            TEXT NOT NULL,
  url             TEXT UNIQUE,
  platform        TEXT,                 -- reddit | facebook | discord | forum | museum_group | collective | ...
  region          TEXT,
  approx_size     TEXT,
  activity_level  TEXT,
  access          TEXT,                 -- public | request_to_join | paid | invite
  rules_quote     TEXT,                 -- the group's own words on promotion/selling
  rules_source    TEXT,
  promo_policy    TEXT NOT NULL DEFAULT 'unknown', -- allowed | allowed_with_limits | promo_thread_only | no_promo | unknown
  joined_as       TEXT,                 -- which disclosed brand/person account joined (null = not joined)
  join_status     TEXT NOT NULL DEFAULT 'not_joined', -- not_joined | requested | member | left | banned
  conversation_angle TEXT,
  evidence_url    TEXT,
  checked_at      TEXT,
  provenance      TEXT
);
CREATE TABLE IF NOT EXISTS community_tag (
  community_id INTEGER NOT NULL REFERENCES community(id),
  tag_id       INTEGER NOT NULL REFERENCES tag(id),
  weight       REAL NOT NULL DEFAULT 1.0,
  PRIMARY KEY (community_id, tag_id)
);

-- Collectors, galleries, museums, auction houses, collector groups, foundations: anyone who buys or places work.
CREATE TABLE IF NOT EXISTS organization (
  id              INTEGER PRIMARY KEY,
  name            TEXT NOT NULL,
  type            TEXT,                 -- individual | gallery | museum | auction_house | collector_group | foundation | fair | prize | consultant
  region          TEXT,                 -- us | uk | au
  city            TEXT,
  what_they_collect TEXT,
  black_art_focus TEXT,                 -- yes | partial | not_stated  (from their own public statements only)
  black_art_basis TEXT,
  public_contact_route TEXT,            -- business email / form / page; never guessed
  is_individual   INTEGER NOT NULL DEFAULT 0, -- 1 triggers UK GDPR art.14 notice + consent rules (research/08)
  uk_subscriber_type TEXT,             -- UK only: corporate | individual | unknown (unknown = individual; only corporate is cold-sendable, research/08)
  consent_basis   TEXT,                 -- AU only: express | inferred_published (with evidence) | none (none = blocked)
  consent_evidence TEXT,                -- URL + date + snapshot path proving the published address and no no-spam statement
  sendable        TEXT NOT NULL DEFAULT 'review', -- review | yes | no ; set by the compliance gate, never by the drafting agent
  fit_score       INTEGER,
  tier            TEXT,                 -- dream100 | dream500 | wide
  evidence_url    TEXT,
  evidence_date   TEXT,
  provenance      TEXT,
  UNIQUE (name, region)
);
CREATE TABLE IF NOT EXISTS organization_tag (
  organization_id INTEGER NOT NULL REFERENCES organization(id),
  tag_id          INTEGER NOT NULL REFERENCES tag(id),
  weight          REAL NOT NULL DEFAULT 1.0,
  PRIMARY KEY (organization_id, tag_id)
);

-- Open calls, prizes, fairs, auctions, exhibitions, events: the placement ladder (research/06).
CREATE TABLE IF NOT EXISTS opportunity (
  id              INTEGER PRIMARY KEY,
  name            TEXT NOT NULL,
  kind            TEXT,                 -- open_call | prize | fair | auction | museum_acquisition | exhibition | event | residency | grant
  rung            INTEGER,              -- 1 local .. 7 major auction/museum (research/06 ladder)
  organization_id INTEGER REFERENCES organization(id),
  region          TEXT,
  url             TEXT,
  deadline        TEXT,                 -- the external deadline as published
  fee             TEXT,
  eligibility     TEXT,
  status          TEXT NOT NULL DEFAULT 'watch', -- watch | decide | apply_drafted | applied | accepted | rejected | closed
  evidence_url    TEXT,
  checked_at      TEXT
);
CREATE TABLE IF NOT EXISTS opportunity_tag (
  opportunity_id INTEGER NOT NULL REFERENCES opportunity(id),
  tag_id         INTEGER NOT NULL REFERENCES tag(id),
  PRIMARY KEY (opportunity_id, tag_id)
);

-- ---------- the machine ----------
-- A match proposes that a target (community / organization / opportunity) sees an artwork or artist.
CREATE TABLE IF NOT EXISTS match (
  id              INTEGER PRIMARY KEY,
  artwork_id      INTEGER REFERENCES artwork(id),
  artist_id       INTEGER REFERENCES artist(id),
  target_type     TEXT NOT NULL,        -- community | organization | opportunity
  target_id       INTEGER NOT NULL,
  score           REAL NOT NULL,
  reasons         TEXT,                 -- JSON list of matched tags
  status          TEXT NOT NULL DEFAULT 'proposed', -- proposed | drafted | approved | sent | replied | won | lost | skipped
  created_at      TEXT DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS draft (
  id              INTEGER PRIMARY KEY,
  match_id        INTEGER REFERENCES match(id),
  channel         TEXT NOT NULL,        -- email | community_post | dm | form | application | letter
  sender_identity TEXT NOT NULL,        -- the disclosed account/person it goes out as
  to_address      TEXT,                 -- a published business route only
  subject         TEXT,
  body            TEXT NOT NULL,
  compliance      TEXT,                 -- JSON checklist results (research/08): identity, address, opt-out, art.14 notice, likeness
  created_by      TEXT,                 -- agent id
  created_at      TEXT DEFAULT (datetime('now'))
);

-- Nothing is sent, posted, joined or submitted without an approval row from a human with authority.
CREATE TABLE IF NOT EXISTS approval (
  id              INTEGER PRIMARY KEY,
  draft_id        INTEGER REFERENCES draft(id),
  action          TEXT NOT NULL,        -- send | post | join | submit | spend | consign | list
  approver        TEXT NOT NULL,        -- the owner's name as they approved it
  decision        TEXT NOT NULL,        -- approved | rejected | edit
  note            TEXT,
  decided_at      TEXT DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS outreach_event (  -- what actually happened, for cadence and attribution
  id              INTEGER PRIMARY KEY,
  draft_id        INTEGER REFERENCES draft(id),
  target_type     TEXT, target_id INTEGER,
  event           TEXT NOT NULL,        -- sent | posted | joined | submitted | reply | opt_out | bounce | sale
  detail          TEXT,
  at              TEXT DEFAULT (datetime('now'))
);

-- Suppression always wins. Store a SHA-256 of the lower-cased address/handle, never the raw value.
CREATE TABLE IF NOT EXISTS suppression (
  hash            TEXT PRIMARY KEY,
  kind            TEXT NOT NULL,        -- email | domain | handle | community
  reason          TEXT NOT NULL,        -- opt_out | declined | bounced | old_campaign | do_not_contact
  added_at        TEXT DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS placement (     -- consignments out, exhibitions, auctions, museum gifts/acquisitions
  id              INTEGER PRIMARY KEY,
  artwork_id      INTEGER NOT NULL REFERENCES artwork(id),
  opportunity_id  INTEGER REFERENCES opportunity(id),
  organization_id INTEGER REFERENCES organization(id),
  kind            TEXT NOT NULL,        -- exhibition | fair | auction | museum_acquisition | loan | consignment_out
  status          TEXT NOT NULL,        -- proposed | accepted | installed | sold | returned | acquired
  terms           TEXT,
  result_price_usd REAL,
  evidence_url    TEXT,                 -- the public record (catalogue, results page, accession) builds the artist's CV
  at              TEXT
);

CREATE TABLE IF NOT EXISTS sale (
  id              INTEGER PRIMARY KEY,
  artwork_id      INTEGER NOT NULL REFERENCES artwork(id),
  channel         TEXT NOT NULL,        -- shop | online_store | community | collector_direct | fair | auction | marketplace
  match_id        INTEGER REFERENCES match(id), -- attribution back to the distribution step
  price_usd       REAL NOT NULL,
  artist_payout_usd REAL,
  payment_method  TEXT,                 -- card | cash | btc | usdc | other
  buyer_region    TEXT,
  sold_at         TEXT DEFAULT (datetime('now'))
);

CREATE VIEW IF NOT EXISTS artist_cv AS     -- every placement is a line on the artist's CV
SELECT a.name AS artist, w.title, p.kind, p.status, o.name AS venue, p.at, p.evidence_url
FROM placement p JOIN artwork w ON w.id = p.artwork_id
LEFT JOIN artist a ON a.id = w.artist_id
LEFT JOIN organization o ON o.id = p.organization_id;
