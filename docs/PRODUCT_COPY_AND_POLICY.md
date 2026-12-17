# LX Music — Product Copy & Policy

**Version 0.1 · LX Obsidian Labs · User-facing copy and policy**

This file is the source of truth for copy shown to listeners and creators in LX Music, and for the policies that copy describes. It reflects the real v0.1 foundation: an owned-music-only platform where every upload passes a technical scan before it can be published, and where the artist is a first-class identity attached to each track.

Two rules govern every string in this document:

1. The scan checks a file's technical integrity and looks for duplicates **inside LX Music's own catalog**. It does **not** establish legal ownership or clear third-party rights.
2. Nothing here promises a result the product cannot deliver — no invented matches, no invented verification, no invented partners.

Content in `{braces}` is a runtime value (for example `{trackTitle}`), not sample data. Distribution links and contact details are supplied by LX Obsidian Labs at send time; none are invented here.

---

## 1. Voice and terms

- **Voice:** clear, calm, respectful of creators, never accusatory. Say what happened and what the person can do next.
- **Product:** LX Music. **Company:** LX Obsidian Labs. Always write both in full on first mention in a document or email; short form "LX Music" is fine afterwards.
- **Use these terms consistently:**
  - "Owned or licensed music" — not "royalty-free" or "clean" (those imply a legal claim we do not make).
  - "Scan" and "verdict" — not "copyright check" or "clearance".
  - "Artist profile" — the identity a track is attributed to; attribution never relies on editable track text alone.
  - "Catalog" — LX Music's own published music.

---

## 2. Ownership declaration

### 2.1 Consent shown at sign-up (existing, keep verbatim)

> By continuing you agree to upload only music you own or have rights to distribute. LX Obsidian Labs.

### 2.2 Full declaration shown in the upload studio

**Heading:** Before you publish

**Body:**

> LX Music is built for original work. By publishing, you declare that you own this recording and composition, or that you hold written permission from the rights holders to distribute it on LX Music. You confirm the upload does not infringe anyone else's copyright, trademark, or other rights.
>
> Every upload is scanned for file integrity and for duplicates already in the LX Music catalog. The scan is a technical check — it cannot prove who owns a recording or verify licenses on your behalf. Your declaration, and our review where needed, are what keep the catalog trustworthy. If a claim is made against a track you uploaded, you may be asked to provide your rights documentation.

**Confirmation checkbox (existing wording, keep):**

> I confirm I own this music or hold the rights to distribute it. No copyrighted/infringing uploads.

### 2.3 Rights statement field

**Label:** Ownership/rights statement *

**Helper text:**

> A short sentence is enough. Say how you own the work or what permission you hold. Statements under 10 characters are held for review.

**Hint text (existing, keep):** I own this recording/composition or have written permission to distribute it.

**Examples of acceptable phrasing (illustrative — use your own words):**

- "I wrote, recorded and performed this track myself."
- "I hold written permission from the rights holders to distribute this master on LX Music."
- "This is my own composition; the recording is released by my label, which has authorised this upload."

These are phrasing examples, not pre-filled answers. The statement is stored with the track as part of the declaration record.

---

## 3. Upload scan messages

### 3.1 What the scan does

Show this helper text in the upload studio (existing, keep):

> Every upload is scanned (format/signature/hash fingerprint, duplicate check, ownership gate). Only owned/licensed music is allowed.

And the detailed note:

> Scan includes: size/format/signature validation, SHA-256 fingerprint, duplicate-catalog check, ownership declaration gate, corruption/silence heuristic. External ACR/licensed fingerprint providers can be plugged in via backend.

### 3.2 What the scan cannot do

> The scan checks that the file is a valid, supported audio file and that it is not a duplicate of something already in LX Music. It does not verify legal ownership, does not check external rights databases by default, and does not clear a track for you. Only a declaration — and human review where a track is held or flagged — can resolve rights questions.

### 3.3 Verdicts and user-facing copy

| Verdict | Status label | Message shown to the creator | What happens next |
|---|---|---|---|
| `approved` | **Published** | "Scan passed. Your track is live in your catalog and the discovery feed." | Track is stored and visible publicly (status becomes `published`). |
| `pending_review` | **In review** | "Scan complete — we're holding this track for review. It's saved but not public yet. We'll let you know as soon as a decision is made." | Track stays hidden until a moderator decides. |
| `rejected` | **Blocked** | "This upload was blocked at the scan, so it wasn't published. {reason} You can fix the issue and upload again." | No public track. Reason is shown from the list below. |
| `copyright_flagged` | **Flagged** | "This upload was flagged for a possible rights conflict. It isn't public while we review it. Keep your rights documentation ready — our moderation team will look at it." | Track stays hidden pending review. Do not state that infringement was proven. |

**UI state names:** use **Passed**, **Blocked**, **In review**, **Flagged**. "Blocked" is a hard gate (no declaration, duplicate fingerprint, invalid file) that stops the upload before it can be published. "In review" and "Flagged" mean the file is saved but hidden while a person looks. Never label a held or flagged track as "infringing" — those states are a request for review, not a finding.

### 3.4 Reason-specific text for a failed scan

Use these in the `{reason}` slot of the rejected message, and in the upload form's inline message:

- **File could not be read:** "We couldn't read that file. Choose the audio file again and retry."
- **Under 16 KB:** "That file is too small to be a music track. Check that you selected the full audio file."
- **Over 80 MB:** "That file is over the 80 MB upload limit. Use a smaller file."
- **Unsupported format:** "This format isn't supported. Choose a supported audio file and try again."
- **Signature mismatch:** "The file's contents don't match a supported audio format, so we couldn't scan it."
- **Ownership not declared:** "Publishing requires an ownership or rights declaration. Confirm you own the music or have written permission to distribute it."
- **Statement too brief (held for review):** "Your rights statement was too brief for us to record clearly, so we've held the track for review. Add a longer statement and resubmit."
- **Empty or corrupted:** "This file appears empty or corrupted — we couldn't find readable audio. Check the export and try again."
- **Duplicate fingerprint:** "This audio fingerprint already exists in the LX Music catalog, so we can't publish a second copy. If this is your own work already on LX Music, you don't need to upload it again."

The duplicate message describes a catalog match only. Do not describe it as a copyright finding or an accusation.

---

## 4. Community guidelines (owned music only)

**Title:** LX Music Community Guidelines

**Intro:**

> LX Music exists so creators can share work that is theirs. These rules apply to every upload, profile, comment and playlist on the platform. LX Obsidian Labs may hold, hide or remove content that breaks them.

1. **Upload only music you own or are licensed to distribute.** If you did not create the recording or composition yourself, you need written permission from the rights holders.
2. **Don't upload someone else's work.** Cover versions, samples, remixes and leaked or ripped recordings need the relevant rights before you publish them here.
3. **One track, one entry.** Don't re-upload a file that is already in the LX Music catalog. Duplicate fingerprints are blocked at the scan stage.
4. **Attribute honestly.** Tracks are tied to your artist profile. Don't misrepresent who made, performed or owns a recording.
5. **Keep metadata accurate.** Use the real title, artist and genre. Don't use misleading titles or artwork to attract plays.
6. **Be respectful.** No harassment, hate speech, threats, spam or impersonation in bios, comments or profile names.
7. **Protect people's privacy.** Don't post private information about yourself or others.
8. **Report problems.** If you believe a track breaks these rules, report it so our moderators can review it.

**Enforcement note:**

> A scan verdict is automated and technical. A held or flagged track is not a finding of infringement — it means a person needs to look. Confirmed violations can lead to a track being removed or an account being restricted. Rights holders who believe content on LX Music infringes their work can contact LX Obsidian Labs through the app's support channel with their documentation.

---

## 5. Artist and profile bio prompts

Fields below map to the real artist profile (`artist_name`, `bio`, `cover_path`) and track metadata (`title`, `genre`, `description`). Attribution is stored on the profile, not inferred from editable text.

### 5.1 Artist profile

**Artist name**
- Label: `Artist name`
- Helper: "The name shown on your tracks. This is your public artist identity and is separate from your account username."

**Bio**
- Label: `Bio`
- Helper: "Tell listeners who you are and what you make. Mention your genre, your process, or what you're working on. Keep it respectful and accurate."
- Hint: "Draft a short introduction to your music."

**Cover image**
- Label: `Cover image`
- Helper: "Use an image you own or have the rights to use."

**Verification**
- Helper: "Verification is controlled by LX Obsidian Labs and is not awarded automatically. Don't claim verified status in your bio."

### 5.2 Track metadata

**Title**
- Label: `Title`
- Hint: "Track title"

**Genre**
- Label: `Genre`
- Hint: "e.g. Hip-Hop, House, Lo-fi" *(format example, not a seeded genre)*

**Description**
- Label: `Description`
- Hint: "Add context for listeners — the story, the equipment, the collaborators."

### 5.3 Attribution note shown near upload

> Your track is credited to your artist profile. Editing the artist name in a track does not change who the upload is attributed to.

---

## 6. Launch announcement email draft

**From:** LX Obsidian Labs
**Subject:** LX Music is here — a home for music you own

**Body:**

> Hello,
>
> Today we're launching LX Music, an Android app for discovering new music and for publishing your own.
>
> LX Music is built around one promise: the music here belongs to the people who made it. You can explore a vertical feed of new tracks, follow creators, build playlists, and upload your own work from the upload studio. Every upload is scanned for file integrity and for duplicates already in our catalog before it can be published.
>
> That scan is a technical check, not a verdict on ownership. We ask every creator to declare that they own the music or hold the rights to distribute it, and we review tracks that need a closer look. It keeps the catalog trustworthy without pretending a machine can settle a rights question.
>
> Your music library on your device stays on your device. LX Music never uploads local files without you choosing to publish them yourself.
>
> Open LX Music on your device to start listening, or head to the upload studio to publish a track you own.
>
> Thank you for helping us build a fair home for independent music.
>
> LX Obsidian Labs

Send note for the LX Obsidian Labs team: the email is ready as written; add your real distribution link at the call to action before sending. None is inserted here.

---

## 7. Notification and message templates

These are single-line strings suitable for the notifications feed (`type` is the existing category key; `message` is the copy). Replace `{braces}` at runtime.

**Upload approved / published** — `type: upload`
> Track "{trackTitle}" scan: approved. Scan passed — your track is now published.

**Upload held for review** — `type: upload`
> Track "{trackTitle}" scan: pending_review. We're reviewing your upload; it isn't public yet.

**Upload rejected** — `type: upload`
> Track "{trackTitle}" scan: rejected. {reason}

**Upload flagged** — `type: upload`
> Track "{trackTitle}" scan: flagged. A possible rights conflict means this track isn't public while we review it.

**New follower** — `type: follow`
> {actorUsername} started following your artist profile.

**New like** — `type: like`
> {actorUsername} liked your track "{trackTitle}".

**New comment** — `type: comment`
> {actorUsername} commented on your track "{trackTitle}": {commentPreview}

**Moderation decision — track removed** — `type: moderation`
> Your track "{trackTitle}" was removed after review because it didn't meet our Community Guidelines.

**Report received** — `type: moderation`
> Thanks for reporting "{trackTitle}". Our moderators will review it.

**Appeal received** — `type: moderation`
> We received your appeal for "{trackTitle}". It stays hidden while we review.

**Appeal upheld** — `type: moderation`
> We reviewed your appeal for "{trackTitle}". The decision stands and the track stays hidden.

**Appeal overturned** — `type: moderation`
> We reviewed your appeal for "{trackTitle}" and changed the decision. It's now published.

---

## 8. Report and appeal

### 8.1 Report a track

**Entry point:** a "Report" action on each public track and comment.

**Prompt:** "Why are you reporting this?"

**Reasons (choose one):**
- "It uses music the creator may not own"
- "It's a duplicate of another track"
- "Misleading title, artist or artwork"
- "Harassment, hate speech or spam"
- "Something else"

**Details field:** Label "Anything else we should know?" Helper: "Add a short description or a link. Don't include private information."

**Confirmation shown to the reporter:** "Thanks for reporting. LX Obsidian Labs will review it. Your report isn't shown to the creator."

**If the report concerns the reporter's own rights:** "If you hold the rights to this recording, say so in the details field and include your documentation."

No timeframe and no outcome is promised at submission.

### 8.2 Appeal a decision

**When it appears:** on a track that is `rejected`, `copyright_flagged`, or was removed after review — "Appeal this decision".

**Intro:** "You can ask us to take another look. An appeal asks for human review; it does not automatically publish the track."

**What to include:** Helper: "Explain why you believe the decision was wrong and attach your rights documentation. Only include information you're comfortable sharing with our moderators."

**Submit button:** "Send for review"

**Confirmation:** "Your appeal was sent. We'll review it and update you here. The track stays hidden while we look."

**Outcome — upheld:** "We reviewed your appeal and the decision stands. The track stays hidden."

**Outcome — overturned:** "We reviewed your appeal and changed the decision. Your track is now published."

**Rules for appeal copy:** never state that a track was proven to infringe; never promise a timeframe; never imply the automated scan settled a rights question.

---

## 9. Consolidated existing strings (do not drift)

Keep these in sync with the app so this document stays the source of truth:

- Sign-up consent: "By continuing you agree to upload only music you own or have rights to distribute. LX Obsidian Labs."
- Upload intro: "Every upload is scanned (format/signature/hash fingerprint, duplicate check, ownership gate). Only owned/licensed music is allowed."
- Confirmation: "I confirm I own this music or hold the rights to distribute it. No copyrighted/infringing uploads."
- Local library: "Allow audio access to scan music on your device. Local files stay on your device and are never auto-uploaded."
- Empty library/uploads: "No uploads yet. Use Upload to publish owned music. Each upload is scanned and tagged to your artist profile."
- Empty activity: "No activity yet. Uploads, scans, likes and follows will appear here."
