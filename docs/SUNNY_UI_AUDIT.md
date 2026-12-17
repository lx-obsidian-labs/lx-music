# LX Music UI/UX Audit & Fixes (Sunny)

Date: 2026-12-17
Scope: `apps/lx-music/lib/**` (Flutter) — premium polish, dead actions, validation, accessibility basics, trust/ownership UX. No backend/secrets added.

## Issues found and fixed

1. **Upload flow could publish weak/invalid metadata**
   - Fixed: required-field validation (title, artist, ownership statement length), clearer error messages, disabled submit while scanning, file size shown, ownership checkbox subtitle.
   - Fixed: scan/ownership copy now states scan reduces risk but does not prove copyright ownership.
   - Files: `lib/screens/upload_screen.dart`, `lib/state/app_state.dart`.

2. **Auth UX gaps (weak validation, no password visibility, generic errors)**
   - Fixed: email/password/username/display-name validation, duplicate email/username friendly errors, password show/hide, loading indicator, disabled controls while busy.
   - Files: `lib/screens/auth_screen.dart`, `lib/state/app_state.dart`.

3. **Feed/discovery actions lacked feedback and had minor UX dead-ends**
   - Fixed: refresh tooltip, clearer empty states, play/pause behavior consistent, “Save to playlist” feedback snackbar, empty playlist message points to Profile.
   - Fixed: Discover search clear state, loading state, empty-result copy, tap-to-play on list rows, local-library note.
   - Files: `lib/screens/feed_screen.dart`, `lib/screens/discover_screen.dart`.

4. **Local device music safety/clarity**
   - Confirmed/fixed copy: local scan is device-only and never auto-uploaded.
   - Fixed: local tracks marked “Local device file (not uploaded)”; local plays are not counted as catalog analytics.
   - Files: `lib/screens/library_screen.dart`, `lib/screens/player_screen.dart`, `lib/state/app_state.dart`.

5. **Profile/playlist UX rough edges**
   - Fixed: sign-out confirmation, playlist creation feedback, playlist empty-state copy, safer fingerprint display, play tooltip.
   - Files: `lib/screens/profile_screen.dart`.

6. **Comments/activity polish**
   - Fixed: comments show loading state, send disabled while sending, reload after send, track title context, avatar initial.
   - Fixed: activity has loading/empty icon state and timestamp/type formatting.
   - Files: `lib/screens/comments_sheet.dart`, `lib/screens/activity_screen.dart`.

7. **Player/service reliability**
   - Fixed: guard against toggling with no track, handle playback errors safely, previous restarts track when >3s, initialized guard.
   - Files: `lib/services/player_service.dart`, `lib/screens/player_screen.dart`.

8. **Small correctness/branding fixes**
   - Fixed broken mojibake separators (`�?�`) to clean separators.
   - Fixed splash to respect existing signed-in user (no forced auth screen on restart).
   - Added consistent “Developed and powered by LX Obsidian Labs.” branding in key surfaces.
   - Files: `lib/screens/splash_screen.dart`, multiple screens, `lib/main.dart` (unchanged logic).

## Dead-button / behavior audit
- Audited buttons/actions: auth submit/toggle, feed refresh/like/follow/comment/save/play/pause/open player, discover search/clear/play/library, upload pick/publish, library permission/rescan/play, comments send, profile sign-out/new playlist/open/play, mini-player play/next/open.
- No intentionally dead buttons remain in audited screens. Actions either perform state changes or show explicit feedback/errors.

## Not changed (out of scope / needs product/backend decision)
- No cloud backend wiring, real ACR provider, DRM, or signed CDN.
- No mock users/music added.
- No secrets added; existing local SQLite flow preserved.

## Validation
- Static inspection and code review completed in this environment.
- `flutter analyze` / `flutter test` / APK build were **not executed here** (Flutter/Dart SDK not available in this workspace PATH). Recommend running on a Flutter-configured machine/CI.
