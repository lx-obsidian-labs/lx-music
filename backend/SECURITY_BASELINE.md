# Backend security baseline

## Implemented safeguards

- Production startup refuses missing, short, or known-development JWT secrets.
- Public registration cannot create administrator accounts.
- Artist profile creation and audio uploads require an authenticated artist role.
- Public artist and track responses use explicit field projections; filesystem paths, original filenames, hashes, ownership declarations, and moderation internals are not exposed.
- Authentication endpoints and upload requests have basic per-process rate limits.
- JSON request bodies are capped at 256 KB.
- New uploads remain pending review and are not publicly streamable until approved.
- Uploads are checked against supported audio container signatures, and SHA-256 fingerprints are computed incrementally from a file stream rather than loading the full file into memory.
- Android cleartext HTTP traffic is disabled in the app manifest.

## Production requirements still outstanding

- Put the API behind HTTPS and set a real `BASE_URL`; never enable cleartext traffic in production.
- Set `CORS_ORIGINS` to exact trusted web origins.
- Replace the in-memory rate limiter with a shared store when horizontally scaling.
- Add full decoder validation, malware scanning, and a human copyright/takedown process. Signature checks and SHA-256 duplicate checks are useful filters, not proof of file safety or rights ownership.
- Use durable private object storage and backups; do not rely on the local SQLite file for a production multi-user service.
- Add email verification, account recovery, token revocation/rotation, account deletion, data export, audit logging, and monitoring before public launch.
- Configure a production database and test backup/restore and media retention.

## Important deployment note

The mobile app still uses its local SQLite data layer. These backend safeguards do not mean shared accounts, shared catalogue, remote uploads, or remote streaming are already connected in the Flutter client. Those are the next integration phase and require a deployed HTTPS API URL.
