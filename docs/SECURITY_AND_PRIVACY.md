# Security and Privacy

**Status:** Source-informed risk register; not a security certification.

## Authentication
- The backend uses bcryptjs for password hashing and JWT bearer tokens.
- Backend startup now rejects a missing or shorter-than-32-character JWT_SECRET in production. Development retains a clearly named development-only fallback; never deploy with it.
- Review token expiry, revocation, refresh strategy, secret rotation and account recovery.
- The Flutter local database uses SHA-256 with the user ID as salt for its local password verifier. This is not a production password hashing scheme; migrate to Argon2id, scrypt or a properly configured PBKDF2/bcrypt implementation.

## Authorization and API
- Audit every route for authentication, ownership checks and role authorization.
- Public registration now permits only listener or artist roles; it cannot grant administrator privileges.
- Production CORS now uses the comma-separated CORS_ORIGINS allowlist. Configure exact trusted origins before deployment.
- Add rate limiting, request-size limits, input validation, consistent error handling and security headers.
- Avoid returning private user data from public artist endpoints.
- Verify users can only read or mutate their own records unless a documented public action is intended.

## Upload and media storage
- Treat every uploaded file as untrusted.
- Validate file content, extension, MIME type and size; do not rely on client checks.
- Raw upload files are no longer exposed through a public static /uploads mount. The stream endpoint rejects tracks until their scan_status is approved.
- Generate server-side names and prevent path traversal.
- Backend uploads are now held in pending_review rather than auto-approved. A real moderation workflow and isolated malware/audio validation pipeline are still required before any upload can be published.
- Define retention, takedown, moderation, repeat-infringer handling and deletion.
- A hash/fingerprint and ownership declaration do not prove copyright ownership.

## Privacy and operations
- Minimize collection of account and creator data.
- Define retention, export, correction and deletion.
- Keep secrets out of source, APKs, logs and error responses.
- Publish creator terms, privacy notice, moderation policy and rights/takedown process before launch.
