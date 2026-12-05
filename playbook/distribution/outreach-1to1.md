# Playbook: 1:1 outreach to collectors, galleries, museums and auction specialists

Not legal advice. A lawyer reviews the UK and AU rules and the footer once (on the owner's checklist).

**The principle:** one specific painting or artist, one specific reason it fits *their* stated interest, from a real person at Black Thoughts. No sequences of bumps and no volume.

## Who can be contacted, by country

| Region | Organizations (galleries, museums, auction depts, foundations, fairs) | Named individuals (private collectors) |
|---|---|---|
| **US** | Email through the published business route. CAN-SPAM applies to B2B too | Only through a published business or professional route (their gallery, foundation or advisory). Never a guessed or personal email |
| **UK** | Only when `uk_subscriber_type = corporate` (a company address). Must include sender ID and opt-out. A named work email is personal data: legitimate-interests assessment plus an Article 14 notice in the first email | Sole traders and some partnerships count as individuals and need consent. **No cold offer.** Reach them through their institution, a fair or an introduction, or after they opt in |
| **AU** | Needs a `consent_basis`. "Inferred" is valid only if the address is conspicuously published, there is no no-spam statement, and the message relates to the person's role. Store the evidence | **No cold email.** Same as the UK: through institutions, fairs and opt-in |

Texts and calls: **none** without a stored written-consent record (TCPA; Florida FTSA). The outreach agent has no SMS or call capability.

LinkedIn and Instagram DMs: the agent **drafts only**, and a human sends each one by hand. No automation, which LinkedIn's User Agreement §8.2 bans.

## Every email must have

- From: a real person at Black Thoughts on a verified sending domain (SPF/DKIM/DMARC). Never "from" an owner unless that owner sends it themselves.
- A subject that says what it is, e.g. "A Sade portrait by [artist], for your collection's focus on [stated interest]".
- The body:
  1. why them (quote their stated collecting interest, with the source);
  2. the work (image link, size, medium, price or "price on request");
  3. the artist in two lines;
  4. one ask (view it, a call, or a studio or shop visit).
- Footer:
  - the shop's legal name and postal address from owner.md `address`;
  - a line identifying this as a gallery offer;
  - a one-click or reply-to unsubscribe;
  - UK only: the Article 14 notice line (where we got their details, why, and their right to object).

## The pre-send gate

The gate is blocking. It runs at draft time and again at send time.

1. The target has an evidence URL for its contact route, checked recently. No source means not sendable.
2. A suppression check (hashed email, domain and handle). Any hit blocks it, forever.
3. A country rule check (table above): the `sendable` flag is set by the gate, never by the drafting agent.
4. A likeness check: if the painting depicts a real person, the copy can't imply endorsement ([likeness-and-rights.md](likeness-and-rights.md)).
5. The footer is present and correct.
6. An approval row exists, with the approver's words.

## Replies and opt-outs

- Suppress any reply that reads as a no, a stop or an unsubscribe immediately. Ambiguous replies are suppressed first and asked about second. Opt-outs are honoured well inside the legal windows (US 10 business days; AU 5 business days). The target is 24 hours.
- Send one non-marketing confirmation, then stop.
- Interested replies go to the Sales agent (CRM) with the full thread. It is the only answerer.
- Follow up only with real news. No "just checking in".

## Volume

Volume is set by fit, not quotas. A sensible starting cap is a handful of new 1:1 offers per region per week, so every one can be specific. Raise it only if reply quality holds.
