# Playbook: sourcing, scoring and signing artists

The goal is distribution for any artist with "the right amount of talent and capability to generate value". The rubric makes that call repeatable. Agents pre-score; the owners decide.

## Where the Artist Scout looks

Each lead needs an evidence URL and the date it was checked.

1. **Walk-ins, submissions and shop events.** A submission form on the shop's site (owner.md `artist_submissions`) asks for 6–10 images, sizes, prices, an artist statement, a CV and Instagram.
2. **Local shows.** Exhibitor and award lists from the local museums, Black arts collaboratives, art festivals and arts councils listed in owner.md `local_shows`.
3. **Open-call results.** Juried-show results on CaFE and ZAPP: artists who have already been accepted.
4. **HBCU art departments.** Senior and MFA shows (the nearest HBCUs first, then nationwide).
5. **Public social.** Instagram hashtags and the Black Art In America community. Read only. A Scout never DMs; a human sends any first contact after approval.
6. **Referrals** from signed artists.

Never record or infer an artist's race, heritage or identity. Use only what the artist states. If they don't state it, "about African American history" is still a valid fit when the *work's* subject is that history.

## The rubric (100 points)

| Criterion | Points | What earns full marks | Evidence the Scout records |
|---|---|---|---|
| **Craft** | 25 | Technical command of the medium; resolved compositions | 3 strongest images, with a one-line note each |
| **Consistency** | 15 | A recognisable body of work (10+ pieces in one voice) rather than scattered experiments | Portfolio link; count of pieces in the body of work |
| **Story and subject** | 20 | Clear subjects that connect to communities: people, music, history, place. This drives affinity matching | Proposed tags for 3 works |
| **Output capacity** | 10 | Can supply new originals regularly, and owns rights to make prints | The artist's own statement; their source-image practice |
| **Market signal** | 15 | Prior sales, juried shows, press, an engaged following (engagement, not raw follower count) | CV lines with URLs |
| **Professionalism** | 15 | Responsive, documents work (title, size, year, medium), keeps prices consistent across venues | Notes from the first exchange |

**Bands:**
- **80+**: priority sign.
- **65–79**: sign for print-on-demand and shows first, then originals.
- **50–64**: "develop" list. Invite them to shop events and re-review later.
- **Under 50**: a kind decline that invites them to reapply.

## Signing

- **Contract.** A Florida ch. 686 consignment agreement, reviewed by counsel. It must cover:
  - the proceeds held in trust;
  - the stated value for loss;
  - the minimum price;
  - consent to display and reproduce for marketing;
  - the print licence (yes/no, edition sizes, royalty);
  - the resale share;
  - the term and return of works.
- **Price discipline.** One price for each work across the shop, online, fairs and offers. Never discount in public. Raise prices only after sell-through or a placement. This protects the artist's market.
- **Intake for each work:**
  - photos (front, detail, edge, signature);
  - dimensions, medium, year;
  - the story paragraph;
  - tags;
  - source-image rights;
  - the people depicted (which triggers a likeness review);
  - a COA number.

## What goes in the database

- An `artist` row (status, score_total, score_detail JSON, agreement, split).
- One `artwork` row and its `artwork_tag` rows for each piece.
- Each show or sale becomes a `placement` or `sale` row, which feeds `artist_cv`.
