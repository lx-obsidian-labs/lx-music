# LX Music — QA Acceptance Checklist

## Build / static
- [ ] `flutter pub get` succeeds
- [ ] `flutter analyze lib` no errors
- [ ] `flutter test` passes
- [ ] `flutter build apk --debug` produces APK

## Core flows (manual/device)
- [ ] Register (listener/artist), login, logout
- [ ] Upload owned audio: scan passes, track appears in My uploads/feed
- [ ] Upload duplicate: blocked with clear message
- [ ] Upload without rights declaration: blocked
- [ ] Like/follow/comment/playlist persist
- [ ] Feed swipe plays selected track; previous stops
- [ ] Mini/full player play/pause/seek/next/prev
- [ ] Shuffle changes next-track selection without repeating the current item immediately
- [ ] Shuffle and repeat preferences persist after app restart
- [ ] Playback speed (0.5×–2.0×) changes audio rate and persists after app restart
- [ ] Repeat Off stops at queue end when Autoplay Next is disabled
- [ ] Repeat All wraps the queue even when Autoplay Next is disabled
- [ ] Repeat One restarts the current track even when Autoplay Next is disabled
- [ ] Queue sheet shows artwork/current item and selecting an item starts it
- [ ] Sleep timer pauses playback at its deadline and can be cancelled
- [ ] Android notification and lock-screen controls work while app is backgrounded
- [ ] Background playback survives task removal on supported Android devices
- [ ] Local and remote playback both publish correct media metadata
- [ ] Local library scans device; local file not auto-uploaded
- [ ] No dead buttons/placeholders/mock seed data

## Security / trust
- [ ] Production startup fails without a strong JWT_SECRET
- [ ] Public registration cannot create an admin account
- [ ] Production CORS rejects origins outside CORS_ORIGINS
- [ ] Pending-review uploads cannot be streamed or listed publicly
- [ ] No secrets/keys in repo or APK
- [ ] Ownership declaration stored; scan verdict stored
- [ ] Only approved/published tracks public

## Evidence
Record command outputs, APK path/SHA256, device tested, pass/fail per item.

## CI evidence (28 December 2026)
- GitHub Actions run #224 (`52308305679`): dependency resolution, backend upload-validation tests, Dart analysis, Flutter tests, release APK build and artifact upload all passed.
- Commit: `0e058bc7c5ba1c967a803e5bf4cbc645697c4ee4`.
- Artifact: `lx-music-android-apk-224` (APK extracted and verified in the build workspace).
- Physical-device checks remain pending; CI success does not establish notification, lock-screen, OEM background, or playback behavior on hardware.

## Historical status (2026-12-17)
- Foundation code created: YES (`apps/lx-music/lib/*`, Android config, pubspec).
- Flutter analyze/test/APK build: NOT VERIFIED in this session (earlier analyze/build commands timed out/no result captured).
- Mock data: none seeded by design (empty states).
- Secrets: none hardcoded (local SQLite; no backend secrets committed).
