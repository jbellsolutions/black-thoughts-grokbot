# What each function means for Black Thoughts

Black Thoughts sells art, music and books by and about African American history, from a local shop (owner.md `city`) and nationwide. **Paintings are the main line**: the team runs the distribution machine in [distribution/README.md](distribution/README.md), which sources artists, tags each painting, matches it to the communities, collectors and institutions that already care about its subject in the US, UK and AU, and works each artist up a placement ladder to fairs, auctions and museums. Books and records are the shop's catalog alongside.

Every function follows the shared contract in `repo/playbook/distribution/README.md` and the rules in `repo/playbook/VOICE.md`: drafts only, an approver from owner.md `approvers` says yes to every touch, disclosed accounts only, no automated joining, posting or DMs, history with a source, nothing about investment.

## dream-100
**Institutions and specialists.** Museum curators and their collectors' circles and acquisition funds for Black art, auction-house specialists in African American art, the leading galleries and fairs for Black art. A dossier on each one's published interests and one hand-written touch about one specific work or artist. Rules: `repo/playbook/distribution/outreach-1to1.md` and `repo/playbook/distribution/placement-submissions.md`.

## dream-500
**Collectors and galleries in the US, UK and AU.** Each touch offers one specific painting that `repo/distribution/match.py` matched to their stated collecting interest, with the source. UK and AU private collectors are never cold-emailed: they are reached through their institution, a fair, an introduction, or after they opt in. The country rules and the `sendable` flag are in `repo/playbook/distribution/outreach-1to1.md`; the drafting agent never sets `sendable`.

## partners
**Artist Scout and Community Mapper.** The Scout finds artists from public portfolios, shows, open-call results, HBCU senior and MFA shows and referrals, and pre-scores them on the rubric in `repo/playbook/distribution/artist-scoring.md`; the owners decide who signs. The Mapper finds the communities for each gap tag from the matcher, quotes each group's own rule on selling and self-promotion, and sets `promo_policy` (`repo/playbook/distribution/community-participation.md`). Neither ever joins, posts, follows or DMs. Collaborators (historians, educators, book clubs, podcasters) are found here too.

## cold-email
**The Placement desk.** No volume cold email for Black Thoughts. This agent watches open calls, juried shows, festivals, prizes, benefit auctions and fairs; filters each for eligibility; pre-fills the application from the artist's record; and tracks every result as a placement. Every fee is spend and every submit is the owners' yes. Rules: `repo/playbook/distribution/placement-submissions.md`.

## lead-radar
**Buyer Radar.** Public listening for people already asking for art, records or books of a subject: "Black art prints", "jazz portrait for sale", "painting of [a musician]", "African American history books for my classroom", "Juneteenth gift". Read-only, through permitted APIs and public pages; every kept lead has its evidence and goes to Sales. Never a reply from the radar itself.

## content
**The story engine.** The story of every painting, artist, record and book: a social post, a short video, a newsletter feature, and community-post drafts written for each group under its own rules. History with sources; a real person depicted goes through `repo/playbook/distribution/likeness-and-rights.md` first; a work is shown only with the artist's consent. Seasonal anchors: Black History Month, Juneteenth, Kwanzaa, MLK Day.

## speaker
**Press and stage.** Artist features on podcasts, radio and art media; panels and talks at fairs, festivals, HBCUs, churches, schools and libraries. The angle is always the work and its history.

## aeo-seo
**Findability.** Artist and painting pages, local and national search, and being cited in AI answers: "where to buy art by Black artists", "portrait of [a musician] painting", "African American history books for kids", "what is a certificate of authenticity", "what does provenance mean". Provenance, certificates and payment questions are answered as education only (VOICE.md).

## sales-crm
**The sales desk.** The only agent that answers, and the only CRM writer. Every reply from email, DM or comment; customer questions about a work, its story, price and shipping as owner.md has them; wholesale terms; artist submissions (handed to Partners). Closes the sale or the placement and records it with its `match_id`, so the team learns which communities and collectors buy. Opt-outs are suppressed at once. Prices and terms stay with the owners; investing, resale value or fractional ownership gets no draft, one line to the owners.
