# The distribution machine

Paintings are the main line. The machine sources artists, tags each painting, matches it to the communities, collectors and institutions that already care about its subject (US, UK and AU), and works each artist up a placement ladder, from the shop's own walls to fairs, auctions and museums. Books and records ride along as the shop's own catalog.

The nine agents share this machine. Each one's part is in [FUNCTIONS.md](../FUNCTIONS.md); the rules are in the five playbooks here.

## Shared contract (every agent)

- **One distribution database** in the shape of `repo/distribution/schema.sql`, at `data/distribution/distribution.db`. Build it with `python3 repo/distribution/build_db.py` from `repo/distribution/tags.csv` and the owner's private seed CSVs in `data/distribution/seed/`. `tags.csv` ships with no home-region place tags: add a `place` row for the shop's own city and region (owner.md `city`) to the copy in `data/distribution/` before the first build. The seed files (communities, collectors, artists) are private: they come from the owner at install and never go into a pack or a public page.
- **Evidence or it didn't happen.** Every row that drives an action has an evidence URL and the date it was checked.
- **Drafts only.** Every external action goes draft → approval → send. The owners named in owner.md `approvers` approve anything that speaks for the shop: posts, offers, applications, prices, joining a group. An approval records the approver's own words.
- **Suppression** runs at draft time and again at send time. An opt-out or a decline is final.
- **Never infer race or heritage.** Use only what an artist or a person states about themselves. Never call the shop "Black-owned" in copy unless owner.md says to. Never write as an owner unless that owner sends it.
- **No fake accounts.** Only real, named, disclosed accounts. No automated joining, posting, following or DMs. No scraping members. No paid enrichment.

## The loop

1. A new artwork is recorded and tagged (`artwork`, `artwork_tag`).
2. `python3 repo/distribution/match.py <artwork.json>` proposes matches and a gap list (shape: `repo/distribution/artwork.example.json`).
3. Partners (the Community Mapper) researches the gaps.
4. Content, Dream 100, Dream 500 and the Placement desk (cold-email) draft against the matches.
5. An approver says yes.
6. A human, or an approved sender, sends.
7. Sales handles every reply.
8. Each sale or placement is recorded; the artist's CV (`artist_cv`) grows and the artist moves up a rung.

## The playbooks

| Playbook | Used by |
|---|---|
| [artist-scoring.md](artist-scoring.md): where to find artists, the 100-point rubric, signing and intake | partners |
| [community-participation.md](community-participation.md): mapping communities, their own promo rules, how a disclosed account posts | partners, content, lead-radar |
| [likeness-and-rights.md](likeness-and-rights.md): paintings of real people, source images, prints | content, dream-500, sales-crm |
| [outreach-1to1.md](outreach-1to1.md): one work, one reason, one person; US, UK and AU rules; the pre-send gate | dream-100, dream-500, sales-crm |
| [placement-submissions.md](placement-submissions.md): open calls, festivals, auctions, fairs, museums, rung by rung | cold-email (Placement desk), dream-100, speaker |

## The weekly report

The lead's Report adds, once a week: artists scored and signed, works tagged, matches proposed and approved, touches sent, replies, sales by channel and community (from `sale.match_id`), placements by rung, opt-outs, and communities whose rules are still unknown.
