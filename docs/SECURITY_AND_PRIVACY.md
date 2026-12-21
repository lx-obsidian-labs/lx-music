# Security and Privacy

**Status:** Source-informed risk register; not a security certification.

## Authentication
- The backend uses bcryptjs for password hashing and JWT bearer tokens.
- backend/src/server.js currently falls back to dev-secret-change-me when JWT_SECRET is absent. Production startup must reject missing/weak secrets.
- Review token expiry, revocation, refresh strategy, secret rotation and account recovery.
- The Flutter local database uses SHA-256 with the user ID as salt for its local password verifier. This is not a production password hashing scheme; migrate to Argon2id, scrypt or a properly configured PBKDF2/bcrypt implementation.

## Authorization and API
- Audit every route for authentication, ownership checks and role authorization.
- A user-controlled role must never grant administrator privileges at registration.
- Replace permissive CORS with an explicit allowlist for approved origins.
- Add rate limiting, request-size limits, input validation, consistent error handling and security headers.
- Avoid returning private user data from public artist endpoints.
- Verify users can only read or mutate their own records unless a documented public action is intended.

## Upload and media storage
- Treat every uploaded file as untrusted.
- Validate file content, extension, MIME type and size; do not rely on client checks.
- Store files outside the public web root or serve them through authorized routes.
- Generate server-side names and prevent path traversal.
- Add malware scanning in an isolated pipeline before publication.
- Define retention, takedown, moderation, repeat-infringer handling and deletion.
- A hash/fingerprint and ownership declaration do not prove copyright ownership.

## Privacy and operations
- Minimize collection of account and creator data.
- Define retention, export, correction and deletion.
- Keep secrets out of source, APKs, logs and error responses.
- Publish creator terms, privacy notice, moderation policy and rights/takedown process before launch.
