# Flutter API integration foundation

The Flutter app now has a small HTTP client for the existing backend contract.

## Configure a deployed API

```sh
flutter build apk --release --dart-define=LX_API_BASE_URL=https://YOUR-DEPLOYED-API
```

HTTPS is required for non-local endpoints. Localhost, 127.0.0.1 and Android emulator host 10.0.2.2 are permitted for development.

## Supported calls

- Register and login (stores the returned bearer token using Android secure storage)
- Restore and clear the persisted API session
- Current authenticated user
- Public approved-track catalogue
- Authenticated creator tracks and aggregate stats
- Play event, like toggle and follow toggle

## Deliberate integration boundary

This transport is not yet connected to AppState or screens. The API token is stored separately using platform secure storage; it is not written to SharedPreferences or local SQLite. AppState currently identifies users with local string IDs and stores passwords using a local SHA-256 construction; the backend uses integer IDs and bcrypt. Silently mixing those identity systems would risk account/data corruption. Before switching sign-in to the server, implement secure token persistence, a migration/sign-out strategy, and end-to-end tests against a deployed HTTPS API.

Uploads and remote streaming are not included in this client pass. The current backend upload response and stream contract need a separate media integration pass, including server-side file validation and protected storage.
