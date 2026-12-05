# Playbook: showing paintings in communities

The idea is to find the groups that already love what a painting is about (a Sade portrait goes to Sade fans) and put the work in front of them. Platforms allow that only in one shape:
- a **real, named, disclosed** person or brand account;
- that joins by hand;
- that reads the rules;
- that participates before promoting;
- that posts only where the group allows it.

Fake fan accounts, automated joining or posting, mass DMs, cross-posting blasts and scraping members are all banned. Reddit, Meta, Instagram, X, TikTok and Discord each ban them in their own words. Breaking those rules loses the brand's accounts, and that would end the channel.

## The Community Mapper's job (agent, read-only)

For each tag with no or weak targets (the matcher's gap report):
1. Search for the communities: subreddits, Facebook groups, Discords, forums, fan sites, collector clubs, museum affinity groups.
2. For each one, record in `data/distribution/communities-added.csv`:
   - the URL;
   - the platform;
   - its size and activity, as shown on the page;
   - access;
   - **the group's own rule on selling and self-promotion, quoted**;
   - the rules source;
   - `promo_policy`: allowed, allowed_with_limits, promo_thread_only, no_promo or unknown;
   - the tags;
   - the evidence URL and the date checked.
3. Re-check the seeded communities whose `promo_policy` is `unknown`. That is the first job.
4. Never join, post, comment, follow or DM. Never collect member names.

**Access limits found** (they need a human or a token; on the owner's checklist):
- reddit.com refuses unauthenticated reads, so the Mapper needs a Reddit developer token for read-only API access.
- Facebook groups only show up to a logged-in account.

## The brand account(s)

- **One real account per platform**, named for Black Thoughts or for a named staff member who says they work for Black Thoughts in each post. the owners choose who runs it.
- **Disclosure in the post itself**, e.g. "I work with Black Thoughts gallery, which represents this artist." A profile line isn't enough (FTC 16 CFR 255, the employee example).
- A human joins and posts. Agents draft the post, the comment replies and the mod message.

## Posting pattern for each community

| promo_policy | What we do |
|---|---|
| `no_promo` | Don't post the work for sale. At most, take part in genuine discussion; usually skip |
| `promo_thread_only` | Post only in the designated thread or day |
| `allowed_with_limits` | Follow the limits exactly (credit the artist, original work only, frequency caps) |
| `unknown` | First message the moderators: "I'm with a gallery; we have an original [subject] portrait by [artist]. Would a post be welcome, and where?" Post only if they say yes |

**The post itself:**
- Lead with the **story**: who the artist is, why they painted this subject, one detail fans will love.
- Then the image, the artist credit, the size and medium.
- Then a single soft line: "It's an original; details at [link] if anyone's interested". Include it only where links are allowed.
- Answer every comment as the same disclosed person. Never use a second account to boost it.

**Frequency:** at most one Black Thoughts post per community per new relevant work, and never the same post copied across many groups. Each post is written for its group.

**Likeness:** a painting of a real person goes through [likeness-and-rights.md](likeness-and-rights.md) first. In fan groups, never imply the celebrity endorses it, and don't use the celebrity's name as an ad hook or a trending hashtag.

## What gets logged

- An `approval` row for every join and every post.
- An `outreach_event` for every post and reply.
- Any sale that came from the post: `sale.match_id` links back, so we learn which communities actually buy.
- A mod "no" or a removal sets the community's `promo_policy = no_promo` for good.
