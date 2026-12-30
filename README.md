# LX Music

**An Android-first music discovery and independent-creator platform prototype by LX Obsidian Labs.**  
**Version:** 0.1.0+1 · **Stage:** Prototype / active development  
**Documentation review:** 21 December 2026

LX Music combines a Flutter Android client with an early Node.js/Express API foundation. It explores listener discovery and playback, creator profiles, audio submission, social interactions and track moderation. The client and backend currently contain distinct persistence implementations; their end-to-end integration and production deployment are not established by this review.

## Documentation
- [Documentation index](docs/DOCS_INDEX.md)
- [Product specification](docs/PRODUCT_SPEC.md)
- [Architecture and data model](docs/ARCHITECTURE.md)
- [Implementation status](docs/IMPLEMENTATION_STATUS.md)
- [Security and privacy](docs/SECURITY_AND_PRIVACY.md)
- [Testing and quality](docs/TESTING_AND_QUALITY.md)
- [QA acceptance checklist](docs/QA_ACCEPTANCE.md)
- [Roadmap](docs/ROADMAP.md)
- [Master plan](docs/MASTER_PLAN.md)
- [Product copy and policy](docs/PRODUCT_COPY_AND_POLICY.md)

## Source-inspected areas
- Flutter client: registration/login, listener and artist profiles, discovery/search, feed, local audio playback, local library, upload studio, profile/activity and creator interactions.
- Client data: local SQLite schema for users, tracks, artist profiles, likes, follows, comments, playlists, listening history and notifications.
- Backend foundation: Node.js 20+, Express, SQLite, JWT authentication, bcryptjs password hashing, upload handling and API routes.
- Audio checks: file type/size/signature validation, SHA-256 fingerprints and duplicate-detection foundations.

These are source-presence observations, not proof that client/server flows are integrated, tested or deployed.

## Technology
**Android client:** Flutter / Dart 3.9+, Provider, SQLite, just_audio, audio_service, audio_session and device-media access packages.

**Backend:** Node.js 20+, Express 4, SQLite, JWT, bcryptjs, Multer and dotenv. Backend commands are declared in backend/package.json.

## Development
Android client:
```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

Backend:
```bash
cd backend
npm install
npm run dev
```

Backend configuration names are documented in backend/.env.example. Never commit a populated environment file or production secrets. These commands are source-declared; successful execution has not been established in this documentation review.

## Critical verification and security boundaries
- The Flutter client initializes a local SQLite database and restores a local session. The Node API has a separate server-side database/authentication implementation. Confirm actual client API wiring before describing accounts, uploads or social interactions as server-backed.
- The backend includes a development fallback JWT secret. Production startup must fail closed when a strong JWT_SECRET is not configured.
- Review permissive CORS, route authorization, role enforcement, upload validation, static upload exposure, rate limits and error handling before public deployment.
- The local Flutter password verifier uses SHA-256 with a user identifier as salt. This is unsuitable for production password storage; replace it with a dedicated password-hashing algorithm.
- File signatures and hashes are not malware scanning or proof of copyright ownership. Rights declarations require a real moderation and takedown process.
- No production hosting, CDN, independent copyright database, royalties/payouts or public production release is claimed.

## Ownership and rights
Maintained by **LX Obsidian Labs**. Music ownership remains with its rights holders. Before public launch, approve creator terms, distribution rights, takedown procedures, privacy notice, content moderation and licensing/royalty rules.

## License

Licensed under the [MIT License](LICENSE).
