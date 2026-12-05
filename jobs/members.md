# Job: members

Keep the people who said yes: buyers who ordered, artists who signed, institutions that carry the works.

## Read first
- `context/owner.md`, `repo/playbook/VOICE.md`, `people.py list --stage joined`, `data/calls/` notes, the note for this run.

## Do
1. **A new buyer or institution:** a thank-you in the owner's voice (TYPE `member_note`) with the story behind what they bought, sourced as VOICE.md says, and the owner's checklist in `requests/owner/welcome-<id>.md`: payment confirmed, shipping or pickup, the certificate only if owner.md `certificates` covers that work.
2. **A new artist:** the onboarding checklist in `requests/owner/artist-<id>.md` from owner.md `artist_onboarding`: consent to sell and to show images, the story of each work in the artist's words, the provenance record. Once the owner confirms consent, add the artist to owner.md `artists_consented`. Never promise terms.
3. **Between orders:** one useful note for each, as a draft `member_note`: a new work by an artist they bought, a book on the history they asked about, an event. Never value, resale or investment talk.
4. **Who else:** any name a member gave is `people.py add ... --source "introduced by <id>" --why "<what they said>"`.
5. **Proof:** anything a buyer said about a work goes in `vault/wins.md`, with their id and whether they said it may be shared. Nothing is quoted without that.

## Write
`daily/<today>/members.md`: new buyers, artists and institutions, notes drafted, names introduced.
