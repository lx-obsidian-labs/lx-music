# LX Music — System Architecture

**Status:** Source-informed architecture; integration and runtime verification outstanding.

## 1. System overview
The repository contains two application surfaces: a Flutter Android client in lib/ and a Node.js/Express API foundation in backend/. The client currently initializes its own SQLite database and restores a local user session. The backend has a separate SQLite schema, JWT authentication and media-upload routes. The presence of both does not establish that the mobile client is wired to the backend for all workflows.

## 2. Android client
- lib/main.dart bootstraps Flutter and initializes AppState.
- Provider exposes AppState to screens.
- lib/state/app_state.dart coordinates local authentication, discovery, track upload and user actions.
- lib/services/db.dart stores local users, tracks, artist profiles and social records in SQLite.
- lib/services/player_service.dart wraps just_audio and audio-session configuration.
- lib/services/scan_service.dart validates local audio files and computes SHA-256 fingerprints.
- lib/screens/ contains authentication, discovery, feed, library, player, profile, upload and activity screens.

## 3. Backend
- Runtime: Node.js 20+.
- HTTP layer: Express 4.
- Authentication: bcryptjs password hashing and JWT bearer tokens.
- Database: SQLite, initialized by backend/src/db.js.
- Upload handling: Multer disk storage, with configured upload directory and size limit.
- Configuration: backend/.env.example documents PORT, NODE_ENV, JWT_SECRET, DB_PATH, UPLOAD_DIR and BASE_URL.

The backend schema includes users, artist profiles, tracks, track metadata/fingerprints, upload scans, likes, follows, comments, playlists and listening history. Confirm each endpoint's authorization and data ownership rules before production.

## 4. Data and media flows
**Client-local path:** Flutter UI → AppState → local SQLite / local file path → just_audio.

**Backend path:** HTTP client → Express route → JWT authentication where applied → SQLite and upload storage.

A fully integrated path—Flutter client → authenticated API → server media storage/streaming—must be demonstrated by integration tests before it is described as operational.

## 5. Trust boundaries and key decisions
- Client-side validation is for usability, not trusted authorization.
- Backend must enforce identity, ownership, role and publication status server-side.
- Uploads are untrusted files; validate content, size and file signatures in a controlled pipeline.
- Never use the development JWT fallback in production.
- Local and server databases have separate schemas and migration lifecycles; define one canonical account/media source before enabling synchronization.
- Keep provider secrets and signing keys out of the mobile client and repository.

## 6. Open architecture decisions
- Choose production database and media object storage.
- Define API contracts and mobile client integration.
- Define media transcoding, range streaming, CDN and deletion behavior.
- Define role-based moderation and audit logging.
- Define synchronization, offline conflict behavior and migration from local-only records.
