# LX Music — Architecture (v0.1 foundation)

## Scope delivered in this workspace
- **Android app (Flutter)**: premium LX-branded app with auth, artist/listener profiles, vertical discovery feed, music player (just_audio + audio_service), local device library scan, upload studio, playlists, likes/follows/comments, notifications/activity, admin/moderation queue view.
- **Backend (Node/Express + SQLite)**: real REST API with JWT auth, persistent DB, file uploads, streaming endpoints with range support, social graph, upload scan/moderation records, fingerprint/hash duplicate detection.
- **Audio scan pipeline (implemented)**: file type/size/signature validation, metadata extraction, SHA-256 content fingerprint + perceptual-lite hash from PCM header/sample, duplicate match against catalog, ownership declaration gate, moderation status (processing/pending/approved/rejected/flagged). External licensed fingerprint DB hook is interface-ready; no fake match claims.
- **Storage**: originals + processed copies stored on server disk (object-storage adapter interface); local device music stays local (never auto-uploaded).

## Non-negotiables honored
- No mock users/music seeded. Empty states shown until real data exists.
- No hardcoded secrets. JWT secret / config via env.
- No fake backend responses; app uses real local DB and real API.
- Owned-music only: upload blocked until ownership/rights declaration accepted and scan passes.

## Data model (SQLite/Postgres-compatible)
users, artist_profiles, tracks, track_artists, track_metadata, track_fingerprints, track_uploads, upload_scans, likes, follows, comments, playlists, playlist_tracks, listening_history, notifications, reports, moderation_reviews.

## Key decisions
- Artist is first-class entity (`artist_profiles` + `track_artists` join). Track attribution never relies only on editable text.
- Original upload stored immutable; streaming served via processed file/byte-range endpoint.
- Scan verdicts: `approved|pending_review|rejected|copyright_flagged`; only `approved/published` visible publicly.
- Playback: single audio handler, audio_service for background/notification/lockscreen.

## Deferred (reported, not claimed)
- Cloud deployment/CDN, production Postgres/Neon provisioning, signed cloud object storage, external ACR/fingerprint provider integration, Play Store release signing keys, full admin web console, E2E device farm.
