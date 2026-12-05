# Playbook: paintings of real people, and source-image rights

**Not legal advice.** A Florida IP or entertainment lawyer should review this list and the sales wording once (on the owner's checklist).

Paintings of famous people (Sade, musicians, historical figures) are the best fit for affinity distribution. They also carry the most legal risk.

## At intake, for every painting

| Field | Values | Effect |
|---|---|---|
| `subject_people` | names of real people depicted | Non-empty triggers the review below |
| `source_image_rights` | own_photo, licensed, public_domain, unknown | `unknown` **blocks prints and merch** (Warhol v. Goldsmith risk) |
| `likeness_review` | n/a, needed, cleared_original_only, cleared_prints, blocked | Set by a human after the checklist |

## The checklist (from the cases)

1. **Format.** A one-off original carries the lowest risk. Prints, posters and merch of a celebrity likeness are the risky formats (*Comedy III v. Saderup*: lithographs and T-shirts; *Fenty v Arcadia*: T-shirt). Florida § 540.08 has no explicit fine-art exception, so "lower risk" doesn't mean "safe".
2. **Transformative?** Is the likeness raw material for the artist's own expression, or the whole point? Does the value come from the artist's skill or only from the fame? A literal copy of a photo fails on both counts.
3. **No implied endorsement.** Never say "official" or "authorized". Don't use album art or logos, and don't use quotes as testimonials. This matters most in fan groups and in the UK and Australia (passing off and misleading-conduct cases).
4. **Names used descriptively.** Write "Portrait of Sade Adu by [artist]". Don't use the name or face as an ad hook, and don't use the celebrity's trending hashtag.
5. **The source photo.** Record which reference the artist used. Prefer their own photos or licensed references. Keep the record with the work.
6. **Deceased people.** Florida protects a likeness for 40 years after death; California 70 years, with registration. Estates often enforce.
7. **Get a licence or a lawyer's opinion** before any of these:
   - prints or merch of a celebrity image;
   - paid ads featuring it;
   - pushing it into California, the UK or AU markets.
8. **Takedowns.** Respond the same day to any cease-and-desist or platform IP complaint: pause the listing and escalate. Repeat strikes cost the shop its accounts.

## Default decisions

| Situation | Default |
|---|---|
| Original painting of a living celebrity, the artist's own expression, a known source image | `cleared_original_only`: sell the original; organic posts with descriptive naming |
| Same, with prints wanted | `needed` until a lawyer clears it or a licence is in hand |
| Historical figure, long deceased (e.g. 19th-century) | Usually `cleared_prints` after the source-image check |
| Source image unknown | Original only, and only after the artist confirms in writing how it was made |
