# LX Music — Premium MVP Master Plan (LX Obsidian Labs)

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
