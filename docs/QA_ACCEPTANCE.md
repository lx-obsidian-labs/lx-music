# LX Music — QA Acceptance Checklist

## Build / static
- [ ] `flutter pub get` succeeds
- [ ] `flutter analyze lib` no errors
- [ ] `flutter test` passes
- [ ] `flutter build apk --debug` produces APK

## Core flows (manual/device)
- [ ] Register (listener/artist), login, logout
- [ ] Login with Google (Continue with Google button)
- [ ] Upload owned audio: scan passes, track appears in My uploads/feed
- [ ] Upload duplicate: blocked with clear message
- [ ] Upload without rights declaration: blocked
- [ ] Like/follow/comment/playlist persist
- [ ] Feed swipe plays selected track; previous stops
- [ ] Mini/full player play/pause/seek/next/prev
- [ ] Local library scans device; local file not auto-uploaded
- [ ] No dead buttons/placeholders/mock seed data

## Security / trust
- [ ] No secrets/keys in repo or APK
- [ ] Ownership declaration stored; scan verdict stored
- [ ] Only approved/published tracks public
- [ ] Google Sign-In uses OAuth 2.0; verify no raw tokens stored locally

## Evidence
Record command outputs, APK path/SHA256, device tested, pass/fail per item.

## Current status (2026-12-17)
- Foundation code created: YES (`apps/lx-music/lib/*`, Android config, pubspec).
- Flutter analyze/test/APK build: NOT VERIFIED in this session (earlier analyze/build commands timed out/no result captured).
- Mock data: none seeded by design (empty states).
- Secrets: none hardcoded (local SQLite; no backend secrets committed).
