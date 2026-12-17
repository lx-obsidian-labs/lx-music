# LX Music — Premium Research Spec

Owner: LX Obsidian Labs · Project: LX Music · Prepared by Fig (research assistant) · 2026-12-17

## 0. How to use this document

This spec guides the v0.1 → premium build of LX Music: an owned-music-only Android app combining a TikTok-style discovery feed with SoundCloud-style creator uploads. It covers five areas: upload/copyright-scan UX, fingerprinting and metadata, discovery and creator patterns, trust and safety, and a premium checklist. It is written against the real foundation in `docs/ARCHITECTURE.md` (scan pipeline, `approved|pending_review|rejected|copyright_flagged` verdicts, first-class `artist_profiles`).

> **Non-negotiable: scanning detects risk, not proof of ownership.** An automated scan can validate a file and detect duplicate audio. It cannot establish legal ownership, confirm a licence, or clear a copyright. Every user-facing message and internal verdict must reflect that distinction.

This is product and engineering guidance, not legal advice. The copyright citations below are largely US law; other markets (including the EU, under its notice-and-action regime, and South Africa) have their own rules. Confirm complaint, appeal and agent-registration mechanics with counsel for the markets you launch in.

## 1. Owned-music upload and copyright-scan UX

### 1.1 What the scan can and cannot prove

| The scan *can* establish | The scan *cannot* establish |
| --- | --- |
| Container type, signature and size validity, and file integrity. | Legal ownership of the recording or of the composition in the song. |
| Extracted metadata (title, credited artist, duration, tags). | That a sample, remix or interpolation was licensed. |
| Exact-file identity via SHA-256 — "these bytes are the same as before." | Fair use, licensing terms, or territory-specific rights. |
| Near-duplicate detection against LX Music's own catalog using a perceptual fingerprint. | Clearance against catalogs LX has no reference for. |
| Anomalies worth review: missing/contradictory ownership declaration, mismatched metadata, a match to a known track. | A final infringement ruling. A match is a lead for review, not a verdict. |

Why the right-hand column holds:

- ISRC identifies a *recording*, not the composition/work or the performer ([IFPI, ISRC standard](https://isrc.ifpi.org/isrc-standard); [ISO 3901:2019](https://www.iso.org/standard/64817.html)). Scanning one audio file therefore cannot clear publishing rights in the underlying song.
- Commercial matching systems work because rights owners supply reference files. YouTube's Content ID compares uploads against a database submitted by copyright owners and applies that owner's chosen policy (block, monetize or track); a "no match" result only means no match in *that* database ([YouTube Help, "How Content ID works"](https://support.google.com/youtube/answer/2797370?hl=en); ["Using Content ID"](https://support.google.com/youtube/answer/3244015?hl=en)). YouTube also gatekeeps who may supply references and monitors erroneous claims, with repeat abuse leading to loss of access — evidence that a claim is an operational assertion, not a legal finding.
- Chromaprint, the open fingerprinting library behind AcoustID, is explicitly "not a general purpose audio fingerprinting solution" and trades precision and robustness for search performance ([Chromaprint README](https://github.com/acoustid/chromaprint)). It is built for near-identical-audio identification and duplicate detection, not rights adjudication.

### 1.2 Recommended upload flow

1. **Client precheck** — file type and size before upload; show progress, never a fake percentage.
2. **Private ingest** — store the original immutable on server storage; no public URL until approved.
3. **Extract + transcode** — read metadata; produce a streaming copy. Local device-library music stays local and is never auto-uploaded.
4. **Fingerprint + hash** — SHA-256 plus perceptual fingerprint; check internal catalog duplicates.
5. **External ACR hook (optional, later)** — only when a licensed provider is integrated; never render a "cleared" result from a missing provider.
6. **Ownership declaration gate** — require an explicit, recorded rights declaration before publishing. (Kiwi's `PRODUCT_COPY_AND_POLICY.md` owns the exact declaration wording.)
7. **Verdict** — one of `processing`, `pending_review`, `approved`, `rejected`, `copyright_flagged`.
8. **Publish** only `approved` tracks; surface every other state to the owner with a reason.

### 1.3 Verdicts and honest wording

| Internal verdict | Meaning | User-facing wording (principle) |
| --- | --- | --- |
| `processing` | Scan running. | "Checking your file. This can take a moment." |
| `pending_review` | Possible match or flagged declaration awaiting a human. | "We're taking a closer look. We'll let you know." |
| `approved` | Passed automated checks, eligible to publish. | "Ready to publish." Never "Copyright cleared." |
| `rejected` | Failed policy/technical checks. | Give the concrete reason and a fix or appeal path. |
| `copyright_flagged` | Matched a known track or a rights complaint exists. | "We found audio matching another track on LX Music, or received a rights complaint." Do not assert infringement. |

### 1.4 Complaint and appeal

Under US DMCA § 512(c), a service provider seeking the liability limitation must designate an agent, act expeditiously on a compliant notice, not receive a direct financial benefit from infringing activity it can control, and adopt and reasonably implement a repeat-infringer policy ([17 U.S.C. § 512](https://uscode.house.gov/us/usc/t17/s512/); [Cornell LII](https://www.law.cornell.edu/uscode/text/17/512); [US Copyright Office, Online Service Providers](https://www.copyright.gov/onlinesp/)). A compliant notice identifies the work, the material and its location, the complainant's contact details, and includes good-faith and accuracy statements ([govinfo, Title 17 § 512](https://www.govinfo.gov/content/pkg/USCODE-2024-title17/html/USCODE-2024-title17-chap5-sec512.htm)). The statute also protects good-faith takedowns and provides a counter-notice path with restoration normally 10–14 business days after a counter notice, unless the complainant files suit ([Cornell LII, § 512(g)](https://www.law.cornell.edu/uscode/text/17/512)). Designating an agent requires filing contact information with the Copyright Office and publishing it on the site ([37 CFR 201.38](https://www.copyright.gov/title37/201/37cfr201-38.html)).

Product implication: build a notification → disable → notify uploader → counter-notice → restore/escalate workflow, record every step in the audit log, and expose an in-app appeal. `reports` and `moderation_reviews` already exist in the data model; use them rather than ad-hoc state.

## 2. Fingerprinting and metadata best practices

### 2.1 Two different primitives — keep them separate

| Primitive | Answers | Breaks when |
| --- | --- | --- |
| SHA-256 content hash | Are these bytes identical? Integrity and duplicate-of-same-file checks. | Any re-encode, container change or metadata edit changes the hash. |
| Perceptual audio fingerprint | Are these *sounding* the same after compression/transcoding? Near-duplicate detection. | Heavy time-stretching, mixing, or short clips; threshold-dependent. |

Do not use a hash change as evidence of a different recording, or a fingerprint match as evidence of ownership.

### 2.2 Perceptual fingerprinting in practice

- Chromaprint converts audio to chroma features via a short-time Fourier transform, which is robust to lossy codecs, then compresses subfingerprints into 32-bit values ([Lukáš Lalinský, "How does Chromaprint work?"](https://lalinsky.com/2011/01/18/how-does-chromaprint-work.html)). It consumes raw 16-bit PCM only — the application must decode MP3/AAC/FLAC itself and feed uncompressed samples ([AcoustID, Chromaprint](http://acoustid.org/chromaprint); [chromaprint.h](https://github.com/acoustid/chromaprint/blob/master/src/chromaprint.h)).
- AcoustID's search indexes a short window (roughly 0:25–0:40), filters candidates, then scores a full alignment by counting subfingerprints with fewer than two bit errors — index-stage false positives are removed by the full comparison ([Lukáš Lalinský, "AcoustID"](https://lalinsky.com/2010/08/31/acoustid.html)). This is a useful model: cheap candidate retrieval, then a stricter second pass.
- **Recommendations:** store the fingerprint algorithm version alongside each fingerprint so matches can be regenerated after an upgrade; keep the similarity threshold configurable and documented; never auto-reject on a single match — route to `pending_review`; log match scores for appeals and tuning.

### 2.3 Metadata

- **Identifiers:** record ISRC where the creator has one, and use MusicBrainz identifiers (MBIDs) to disambiguate artists, releases and recordings ([MusicBrainz Identifier](https://musicbrainz.org/doc/MusicBrainz_Identifier)). ISRC minimum reference data is ISRC, main artist, track title, version/subtitle, duration, content type and publication date ([IFPI, "Using ISRC"](https://isrc.ifpi.org/why-use-isrc/using-isrc)).
- **Entity granularity:** MusicBrainz treats different performances and remixes as distinct recordings but does not split recordings merely for mastering differences ([MusicBrainz, Style/Recording](https://musicbrainz.org/doc/Style%2FRecording)). Mirror that: don't let a fingerprint threshold collapse a legitimate remix into the original, and don't flag a mastered variant as a duplicate.
- **Creator input fields:** SoundCloud's upload checklist — clear title, description, specific tags, artwork, privacy setting, release date, license and permissions — is a sensible pattern for the upload studio ([SoundCloud Help, "Upload a Track, EP, or Album"](https://help.soundcloud.com/hc/en-us/articles/46021990888219-Upload-a-Track-EP-or-Album-on-SoundCloud)).
- **Delivery:** SoundCloud transcodes uploads to streaming codecs while offering original downloads where enabled ([same source](https://help.soundcloud.com/hc/en-us/articles/46021990888219-Upload-a-Track-EP-or-Album-on-SoundCloud)). LX already keeps the original immutable and streams a processed copy — keep that separation.
- Treat all self-declared metadata as hints for discovery and review, never as proof of rights.

### 2.4 External ACR: what it adds and what it still cannot do

An Automatic Content Recognition (ACR) provider answers a narrower question than "may this be published?": does this audio segment resemble something in the provider's reference set? Its result is a similarity match, not a decision about who owns the master or the composition.

- **Reference-set coverage bounds every result.** A commercial matcher only knows what rights holders or catalogues supply; as with Content ID, a "no match" means no match *in that database*, not a clearance (§ 1.1). LX must disclose the coverage of any ACR step honestly and never turn a missing provider or a no-match into an "approved on rights" claim.
- **Matching is probabilistic and context-sensitive.** Published evaluations show accuracy depends on query length, offset and degradation. An evaluation of musical fingerprinting systems found Chromaprint weak on 8-second queries, most accurate around 30 seconds, and strongest on segments taken from the start of a recording — with a response bias toward "not in the database" when a match should exist ([Porter, "Evaluating musical fingerprinting systems"](https://doi.org/10.82308/20332)). In broadcast monitoring, where music is often in the background and distorted, no system in the BAF benchmark exceeded 47% F1, and low recall plus false positives remained open problems ([BMAT et al., ISMIR 2022, BAF](https://archives.ismir.net/ismir2022/paper/000109.pdf)). ACR work reduces false matches with second-pass checks such as a majority-count threshold and temporal ordering of matched fingerprints before declaring a match ([Agarwaal et al., "Robust and lightweight audio fingerprint for Automatic Content Recognition"](https://arxiv.org/abs/2305.09559)).
- **False positives carry consequences.** The evaluation literature notes that in copyright enforcement false matches must be minimised because incorrect matches can lead to legal or financial consequences, sometimes at the cost of missing genuine matches ([Cortès-Sebastià, "Music Identification with Audio Fingerprinting"](https://www.tdx.cat/bitstream/handle/10803/694234/tgcs.pdf?sequence=)). That argues against flag-first automation: route borderline ACR matches to `pending_review`, keep the track hidden, and let a human decide.
- **LX operating rules for ACR:** (1) send only the submitted upload, never local device-library music; (2) store provider name, reference-set version, match score and threshold; (3) never auto-delete or auto-reject on a single match, and never auto-approve on a no-match; (4) expose the match reason in the appeal flow (§ 1.4) so a creator can contest it; (5) state that external ACR is optional and off by default (§ 1.2 step 5; `docs/MASTER_PLAN.md`).

Rule of thumb: ACR narrows a review queue. It does not establish ownership, a licence, fair use, or territory rights.

## 3. Discovery and creator patterns

### 3.1 TikTok-style music discovery

TikTok's own description of the For You feed gives a usable blueprint: full-screen, swipe-based, autoplaying content; signals from what a user watches, finishes, skips, likes, shares, comments on and follows; a pipeline of select → predict → rank → similarity check → recommendation rules; and a moderation gate where only content that passes moderation enters the recommendable pool ([TikTok, "Introduction to the TikTok recommendation system"](https://www.tiktok.com/safety/en/policies-and-engagement/recommendation-system)). Two details matter for music:

- The **similarity check** deliberately reduces consecutive videos using the same sound to increase variety — directly relevant to a music feed that could otherwise repeat one track ([same source](https://www.tiktok.com/safety/en/policies-and-engagement/recommendation-system)).
- User controls such as **Not Interested**, hiding a creator or sound, refreshing the feed, and reporting are part of the system, not bolt-ons ([TikTok Newsroom, "Discover more of what you love"](https://newsroom.tiktok.com/en-us/discover)).

**LX adaptation:** full-screen vertical card, autoplay with preloaded next track, swipe navigation, and like/follow/comment/share/add-to-playlist actions. Only `approved/published` tracks may enter the ranking pool. Use real signals — completion, replay, skip, like, follow, soundtrack taps — with no fabricated counts. Add a real "Not interested" signal and a same-track variety check.

### 3.2 SoundCloud-style creator and profile patterns

- Make the artist a first-class entity with a profile, uploads, track pages and playlists — LX's `artist_profiles` + `track_artists` model already does this, so attribution never rests on editable text.
- Give owners real insights: SoundCloud's core stats are plays (self-plays excluded), likes, comments, reposts and downloads, with advanced views such as top fans, locations and sources ([SoundCloud Help, "Insights on SoundCloud"](https://help.soundcloud.com/hc/en-us/articles/115003564988-Insights-on-SoundCloud)). Excluding self-plays is a good anti-inflation rule; don't fabricate or round-up metrics.
- SoundCloud tiers basic/artist/pro by upload time, spotlights, analytics and distribution ([SoundCloud Help, "Choosing the Right Subscription"](https://help.soundcloud.com/hc/en-us/articles/360051072534-Choosing-the-Right-Subscription)) — a useful model for a premium tier based on creator tooling, *not* on the right to upload owned music.
- Show moderation state and reasons to the owner on their own tracks, with a clear path to appeal. SoundCloud notes that suspected fake accounts are removed by its Trust and Safety team and their interactions deleted, but play counts are not adjusted ([SoundCloud Help, "Help with SoundCloud Insights"](https://help.soundcloud.com/hc/en-us/articles/45764984867355-Help-with-SoundCloud-Insights)); define your own policy for fake engagement before launch.

## 4. Trust and safety / moderation

- **Policy enforcement points:** rights declaration at upload, automated scan, human review for borderline cases, and post-publication reports. Only approved tracks are publicly visible.
- **Queue and roles:** use `upload_scans`, `moderation_reviews` and `reports`; record reviewer, timestamp, reason and outcome in an audit log. Separate "internal duplicate match" from "external rights complaint" so reviewers see why a track was flagged.
- **Notice-and-action:** implement the § 512 workflow in § 1.4, including designated agent, compliant notice, expeditious takedown, uploader notification, counter-notice, restoration window and repeat-infringer enforcement.
- **Human review:** automated matches are leads, not verdicts. Provide an appeal and never auto-delete on a fingerprint score alone.
- **No false assurance:** do not display a "copyright cleared" or "verified original" badge unless a verified rights process actually produced it. Honest wording protects both users and the brand.
- **Abuse controls:** detect fake plays/likes/follows; define whether offending engagement is removed and how counts are treated. Give users report, block and mute/hide controls on tracks, sounds and creators.

## 5. Premium feature checklist

**Playback reliability (Android).** Use Media3 with a single player plus a media session; configure `setAudioAttributes` with audio-focus handling and `setHandleAudioBecomingNoisy` for headset unplug, prepare the player only in the foreground, and release it in the matching lifecycle method ([Android Developers, "Create a basic media player app"](https://developer.android.com/media/implement/playback-app)). Handle focus loss: duck or pause on transient loss, pause on permanent loss, and don't play after losing focus — Android 12+ enforces fade-out and muting ([Android Developers, "Manage audio focus"](https://developer.android.com/media/optimize/audio-focus)). Run background playback in a foreground `MediaSessionService` so system, notification and lockscreen controls work ([Android Developers, "Background playback with a MediaSessionService"](https://developer.android.com/media/media3/session/background-playback)). Serve audio through a byte-range streaming endpoint; keep the original immutable.

**UX polish.** Consistent Obsidian/Electric-Blue dark theme; every visible control does something; no dead buttons or placeholder data; clear empty, loading and error states; smooth but interruptible motion; player, feed and upload studio feel finished.

**Honesty.** No fake counts, testimonials or "verified" marks. Scan messages use the wording in § 1.3.

**Accessibility.** Aim for at least 24×24 CSS px pointer targets (WCAG 2.2 AA, with 44×44 as the enhanced AAA target) and safe spacing for smaller controls; provide equivalent controls where a target must be small ([W3C, WCAG 2.2](https://www.w3.org/TR/WCAG22/); [Understanding SC 2.5.8](https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum.html)). Apply the same intent to touch targets on Android, plus sufficient colour contrast and screen-reader labels.

**Data boundaries.** Local device-library scans stay on-device; nothing is auto-uploaded. Secrets come from environment/config, never hard-coded.

## 6. Conclusion

The premium differentiator for LX Music is trust plus feel: an honest owned-music pipeline whose scan results are clearly bounded, a discovery feed built on real engagement signals and a moderation gate, first-class creator profiles with genuine stats, and playback that behaves correctly on Android. Fingerprinting and content hashes are useful plumbing for duplicate detection — they are not a rights-proof mechanism, and the product should never present them as one.

## Sources

- [YouTube Help — How Content ID works](https://support.google.com/youtube/answer/2797370?hl=en) and [Using Content ID](https://support.google.com/youtube/answer/3244015?hl=en) — reference-based matching, match policies, eligibility and claim-abuse controls.
- [Chromaprint (AcoustID)](http://acoustid.org/chromaprint), [README](https://github.com/acoustid/chromaprint), [chromaprint.h](https://github.com/acoustid/chromaprint/blob/master/src/chromaprint.h), [Lalinský, "How does Chromaprint work?"](https://lalinsky.com/2011/01/18/how-does-chromaprint-work.html), [Lalinský, "AcoustID"](https://lalinsky.com/2010/08/31/acoustid.html) — fingerprint algorithm, PCM input, index-then-score matching, stated limits.
- [Porter, "Evaluating musical fingerprinting systems"](https://doi.org/10.82308/20332), [BMAT et al., ISMIR 2022 — BAF dataset](https://archives.ismir.net/ismir2022/paper/000109.pdf), [Agarwaal et al., 2023 — ACR fingerprint](https://arxiv.org/abs/2305.09559), [Cortès-Sebastià, "Music Identification with Audio Fingerprinting"](https://www.tdx.cat/bitstream/handle/10803/694234/tgcs.pdf?sequence=) — query-length/offset sensitivity, false-positive and recall trade-offs, second-pass match checks, and the cost of false matches in rights enforcement.
- [IFPI — ISRC Standard](https://isrc.ifpi.org/isrc-standard), [Using ISRC](https://isrc.ifpi.org/why-use-isrc/using-isrc), [ISO 3901:2019](https://www.iso.org/standard/64817.html) — recording identifier scope and minimum reference metadata.
- [MusicBrainz — Identifier](https://musicbrainz.org/doc/MusicBrainz_Identifier), [Style/Recording](https://musicbrainz.org/doc/Style%2FRecording) — disambiguation and recording-granularity conventions.
- [17 U.S.C. § 512](https://uscode.house.gov/us/usc/t17/s512/), [govinfo text](https://www.govinfo.gov/content/pkg/USCODE-2024-title17/html/USCODE-2024-title17-chap5-sec512.htm), [Cornell LII](https://www.law.cornell.edu/uscode/text/17/512), [US Copyright Office](https://www.copyright.gov/onlinesp/), [37 CFR 201.38](https://www.copyright.gov/title37/201/37cfr201-38.html) — notice-and-takedown, counter-notice, agent designation.
- [TikTok — Recommendation system](https://www.tiktok.com/safety/en/policies-and-engagement/recommendation-system), [Newsroom — Discover](https://newsroom.tiktok.com/en-us/discover) — feed signals, ranking, similarity check, moderation gate and user controls.
- [SoundCloud Help — Upload](https://help.soundcloud.com/hc/en-us/articles/46021990888219-Upload-a-Track-EP-or-Album-on-SoundCloud), [Insights](https://help.soundcloud.com/hc/en-us/articles/115003564988-Insights-on-SoundCloud), [Subscriptions](https://help.soundcloud.com/hc/en-us/articles/360051072534-Choosing-the-Right-Subscription), [Insights FAQ](https://help.soundcloud.com/hc/en-us/articles/45764984867355-Help-with-SoundCloud-Insights) — creator upload fields, transcoding, stats and tier patterns.
- [Android Developers — Media player app](https://developer.android.com/media/implement/playback-app), [Audio focus](https://developer.android.com/media/optimize/audio-focus), [Background playback](https://developer.android.com/media/media3/session/background-playback) — Media3, focus handling and foreground service.
- [W3C — WCAG 2.2](https://www.w3.org/TR/WCAG22/), [Understanding SC 2.5.8](https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum.html) — target-size and accessibility guidance.

## Editorial originality and attribution check

Claims are drawn from the primary/official sources listed above and synthesised into LX-specific recommendations; each source is linked to the claim it supports. Technical claims (PCM-only fingerprint input, index-then-score matching, recording-vs-composition scope of ISRC) were checked against the source text rather than inferred. ACR-limit claims (query-length and offset sensitivity, benchmark F1 ceilings, false-positive/recall trade-offs, second-pass matching) are drawn from the cited evaluations; the arXiv abstract was read directly, while the other evaluations are cited from their published abstracts/results. Legal statements are scoped to the cited US statute and flagged as non-advice for other jurisdictions. Interpretation — the verdict-to-wording table, the "match is a lead, not a verdict" rule, the "scanning detects risk, not proof of ownership" framing, and the LX adaptation of discovery/creator patterns — is labelled as recommendation, not sourced fact. This is an editorial review of attribution and support, not a similarity-checker result.
