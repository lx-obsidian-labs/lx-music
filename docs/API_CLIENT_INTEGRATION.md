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
- Public approved-track catalogue with remote `Track` model mapping and stream URL generation
- Discover screen section for the shared online catalogue; approved remote tracks play through the existing `just_audio` player while local file playback remains supported
- Public artist directory, authenticated current-profile lookup, and safe artist-profile creation when one is missing
- Authenticated multipart audio uploads with ownership declaration; the client first ensures the account has an artist profile
- Authenticated creator tracks and aggregate stats
- Play event, like toggle and follow toggle

## Deliberate integration boundary

The public catalogue and remote playback are connected to AppState and Discover. The API token is stored separately using platform secure storage; it is not written to SharedPreferences or local SQLite. AppState currently identifies users with local string IDs and stores passwords using a local SHA-256 construction; the backend uses integer IDs and bcrypt. Silently mixing those identity systems would risk account/data corruption. Before switching sign-in to the server, implement an explicit account migration/sign-out strategy and end-to-end tests against a deployed HTTPS API.

The client can submit audio as multipart data and create an artist profile. The current remote catalogue is read-only in the app: remote likes, follows, comments, artwork delivery, authenticated creator dashboard synchronization, and offline caching still need integration. Public online playback works only for approved tracks on a deployed API. Server-side MIME validation still relies on the client-provided content type; production must add file signature/decoder validation and malware scanning. Do not expose the upload directory as a public static folder.
