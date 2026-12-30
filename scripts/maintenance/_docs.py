import os
base = r"C:\Users\KAIRO VILANE NATHAN\.openmausbot\workspaces\d4921155-834b-4c6c-84f2-9cde2081e311\apps\lx-music\docs"
os.makedirs(base, exist_ok=True)
def w(n,s): open(os.path.join(base,n),'w',encoding='utf-8').write(s)

w('MASTER_PLAN.md', """# LX Music — Premium MVP Master Plan (LX Obsidian Labs)

## Product
LX Music: Android music streaming + creator social platform. Discovery feed (swipe), creator uploads, artist profiles, social (follow/like/comment/playlist), local library. Brand: "LX Music — Developed and powered by LX Obsidian Labs."

## Non-negotiables
- No placeholders/mock data/fake users/hardcoded secrets/dead buttons.
- Owned/licensed music only. Every upload scanned (type/signature/size/corruption, SHA-256 fingerprint, internal duplicate match, rights declaration gate). Scan flags risk; **it does not prove ownership**. Suspicious/undeclared = blocked or pending review.
- Artist is a first-class entity; tracks linked by artist profile ID (not free text only).
- Local device audio stays local; never auto-uploaded.

## MVP acceptance gates
1. Auth: register/login/logout, session persisted.
2. Upload: pick audio -> metadata -> rights declaration -> scan -> blocked/approved/published status shown; duplicate fingerprint blocked.
3. Discovery: vertical feed shows only approved/published catalog tracks; play/pause/next/prev; like/follow/comment/playlist work.
4. Profiles: artist profile shows tracks/plays/followers; follow toggles.
5. Player: mini+full player, seek, queue, background-capable service config.
6. Library: device scan with permission; local playback only.
7. Quality: `flutter analyze` clean, `flutter test` pass, debug APK builds; release signing configured (no keys committed).

## Architecture
- Flutter app (`lib/`) + local SQLite (offline-first). 
- Backend (`backend/`, Node/Express + SQLite dev/Postgres-ready): JWT auth, uploads, range streaming, scan/moderation, social APIs. `.env.example` only.
- Storage: originals private; processed/served via controlled endpoint/CDN later.

## Work split / status
- Ada: master plan/gates (this doc). DONE.
- Lin: backend API + migrations + scan endpoint + streaming range + API docs. DEFERRED (quota-blocked).
- Rigel: tests, analyze/build, APK artifact + QA report. DEFERRED (build not verified).
- Fig: research/spec citations. DONE (this pass).
- Sunny: UI polish, dead-action audit, accessibility/empty/loading/error states. PARTIAL (foundation built; audit pending).
- Kiwi: in-app copy/policy/launch templates. DONE (this pass).

## Risks / blockers
- No external ACR/fingerprint provider configured (internal hash only) — disclose honestly.
- Cloud deploy/CDN/Postgres/signing keys deferred until credentials/infra provided.
- Audio focus/headset/media-session needs device verification.
- Team assignments returned quota-exceeded (0 tool calls) for Ada/Lin/Rigel/Fig/Sunny/Kiwi; CEO produced baseline docs directly.
""")

w('QA_ACCEPTANCE.md', """# LX Music — QA Acceptance Checklist

## Build / static
- [ ] `flutter pub get` succeeds
- [ ] `flutter analyze lib` no errors
- [ ] `flutter test` passes
- [ ] `flutter build apk --debug` produces APK

## Core flows (manual/device)
- [ ] Register (listener/artist), login, logout
- [ ] Upload owned audio: scan passes, track appears in My uploads/feed
- [ ] Upload duplicate: blocked with clear message
- [ ] Upload without rights declaration: blocked
- [ ] Like/follow/comment/playlist persist
- [ ] Feed swipe plays selected track; previous stops
- [ ] Mini/full player play/pause/seek/next/prev
- [ ] Local library scans device; local file not auto-uploaded
- [ ] No dead buttons/placeholders/mock seed data

## Security / trust
- [ ] No secrets/keys in repo or APK
- [ ] Ownership declaration stored; scan verdict stored
- [ ] Only approved/published tracks public

## Evidence
Record command outputs, APK path/SHA256, device tested, pass/fail per item.

## Current status (2026-12-17)
- Foundation code created: YES (`apps/lx-music/lib/*`, Android config, pubspec).
- Flutter analyze/test/APK build: NOT VERIFIED in this session (earlier analyze/build commands timed out/no result captured).
- Mock data: none seeded by design (empty states).
- Secrets: none hardcoded (local SQLite; no backend secrets committed).
""")

w('PRODUCT_COPY_AND_POLICY.md', """# LX Music — Product Copy & Policy (LX Obsidian Labs)

## Brand
LX Music — Developed and powered by LX Obsidian Labs.

## Ownership declaration (upload gate, required)
"I confirm I own this music or have all rights/permissions to distribute it on LX Music. I understand unauthorized copyrighted material is not allowed and may be removed."

## Scan messages
- Pass: "Scan complete. Format/signature verified, fingerprint recorded, no internal duplicate found. Published to your catalog."
- Duplicate: "Upload blocked: this audio matches an existing catalog fingerprint (possible duplicate/copyright conflict)."
- Missing rights: "Upload blocked: rights/ownership declaration is required."
- Corrupt/unsupported: "Upload blocked: file is unsupported or corrupted."
- Review: "Held for review: we could not confirm this upload is safe to publish. You'll be notified."
- Disclaimer (policy): "Automated scanning helps detect risk but does not prove ownership or guarantee copyright clearance."

## Community guidelines (short)
Only upload music you own or are licensed to share. No impersonation, stolen content, or misleading metadata. Respect other creators. Report abuse from the track menu.

## Artist bio prompt
"Tell listeners who you are, your sound, and what you create."

## Launch announcement (email draft)
Subject: LX Music is live — your sound, your rules.
Body: LX Music by LX Obsidian Labs is here. Discover new tracks in a swipe feed, follow artists you love, and upload music you own. Every upload is scanned and rights-checked before publishing. Open LX Music and play your first track.

## Notifications
- "Your track '{title}' passed scan and is published."
- "Your track '{title}' was blocked: {reason}."
- "{user} liked/commented on/followed you."
""")

w('RESEARCH_PREMIUM_SPEC.md', """# LX Music — Premium Spec & Research Notes

## What upload scanning can/cannot prove
- Can: validate container/signature/size, extract metadata, compute content hash/fingerprint, detect exact/near internal duplicates, flag suspicious/missing declarations.
- Cannot alone: prove legal ownership or guarantee no external copyright conflict. Requires rights declaration, complaint/appeal process, and (when available) licensed ACR/fingerprint provider.

## Recommended pipeline
1. Client precheck (type/size). 2. Server ingest to private storage. 3. Metadata+transcode. 4. Fingerprint/hash + internal match. 5. Optional external ACR match. 6. Rights declaration required. 7. Moderation status (pending/approved/rejected/flagged). 8. Publish only approved.

## Discovery/feed (TikTok-style for music)
- Full-screen vertical card, autoplay current, preload next, swipe navigation.
- Actions: like, follow artist, comment, share, add-to-playlist, open artist/track.
- Ranking signals: recency, follows, likes, completions/replays, skips (no fake counts).

## Creator (SoundCloud-style)
- Artist profile (first-class), uploads, track pages, playlists, stats (plays/likes/followers), moderation state visible to owner.

## Trust & safety
- Owned-music-only policy, report action, takedown/appeal path, repeat-infringer enforcement, audit log for moderation. No public claim of "copyright cleared" without verified rights process.

## Premium checklist
- Consistent dark Obsidian/Electric Blue system, smooth motion, no dead controls.
- Clear empty/loading/error states, accessible contrast/tap targets.
- Reliable playback (audio focus, headset unplug, background notification).
- Honest scan messaging; no deceptive metrics.

## References (starting points)
- Google Play music/audio policy & intellectual property guidance: https://support.google.com/googleplay/android-developer/topic/9969537
- YouTube Content ID overview (fingerprinting concept, limits): https://support.google.com/youtube/answer/2797370
- AcoustID/Chromaprint open fingerprinting: https://acoustid.org/chromaprint
- Apple Human Interface Guidelines (media/playback patterns): https://developer.apple.com/design/human-interface-guidelines/playing-audio
- Android media app architecture (Media3/audio focus): https://developer.android.com/media/media3
""")
print('ok')
