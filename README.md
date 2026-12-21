# LX Music

**An Android-first music discovery, playback and creator-upload prototype by LX Obsidian Labs.**  
**Version:** 0.1.0+1 · **Stage:** Prototype / active development  
**Documentation review:** 21 December 2026

LX Music explores a creator-focused music experience: listeners can discover and play tracks, while creators can register, manage an artist identity and submit original or properly licensed audio. The current repository is a Flutter application with local SQLite persistence and device-local audio playback. It is **not yet a hosted streaming service or production social network**.

## Documentation

- [Documentation index](docs/DOCS_INDEX.md)
- [Product specification](docs/PRODUCT_SPEC.md)
- [Architecture and data model](docs/ARCHITECTURE.md)
- [Implementation status](docs/IMPLEMENTATION_STATUS.md)
- [Security and privacy](docs/SECURITY_AND_PRIVACY.md)
- [Testing and quality](docs/TESTING_AND_QUALITY.md)
- [Roadmap](docs/ROADMAP.md)

## Source-inspected capability areas

- Email/username registration and local sign-in.
- Listener and artist account selection.
- Discover feed and track search.
- Local audio file selection and playback.
- Creator upload form with title, artist, genre, description and rights declaration.
- File-format, size, header and SHA-256 fingerprint checks before local track registration.
- Local artist profiles, likes, follows, comments, playlists, listening history and notifications represented in the SQLite schema.
- User activity, profile and library screens.

The presence of a screen or database table is not proof that every workflow is complete, secure or production-ready. See [Implementation status](docs/IMPLEMENTATION_STATUS.md).

## Technology

- Flutter / Dart (Dart SDK constraint: `^3.9.0`).
- Provider for application state.
- SQLite through `sqflite`.
- `just_audio`, `audio_service` and `audio_session` for playback foundations.
- `file_picker`, `on_audio_query` and `permission_handler` for local media access.
- Shared Preferences for local session restoration.

## Development

Install the Flutter stable SDK compatible with Dart 3.9, then run:

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

These are standard project verification commands; results have not been executed or verified as part of this documentation review.

## Important product and security boundaries

- Track records and playback paths are currently device-local; no hosted media storage, CDN, remote API or cross-device synchronization is established by the inspected code.
- A local file scan is a format/integrity heuristic, not malware scanning, copyright verification or legal clearance.
- A user rights declaration is not independent proof of ownership or distribution rights.
- The current password verifier uses SHA-256 with a user identifier as salt. This is not an appropriate production password-storage design; replace it with a dedicated password-hashing algorithm before real accounts or sensitive data are used.
- Do not represent local likes, follows, comments or notifications as a live multi-user social service.

## Ownership and licensing

Maintained by **LX Obsidian Labs**. The repository does not grant rights to music uploaded by users or third parties. Before public distribution, define the platform licence, creator terms, takedown process, rights review and privacy notice.
