# Testing and Quality Plan

**Status:** Automated CI checks passed for commit `0e058bc7c5ba1c967a803e5bf4cbc645697c4ee4` in GitHub Actions run #224 on 28 December 2026. Physical-device, API smoke and full integration checks remain pending.

## Flutter client checks
```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

Test registration/login/logout, local session restoration, database persistence, file picker behavior, invalid/oversized/corrupt audio, duplicate fingerprints, playback queue, permissions and app restart recovery. Verify shuffle/repeat/playback-speed preferences survive app restart and that playback speed changes actual output rate. Add manual device checks for shuffle, Repeat Off/All/One with Autoplay Next both enabled and disabled, queue selection, sleep timer expiry/cancellation, notification controls, lock-screen controls, audio focus and background playback.

## Backend checks
```bash
cd backend
npm install
npm run migrate
npm run dev
```

The backend manifest declares start/dev/migrate scripts but no test script. Add automated tests for:
- Register/login and invalid credentials.
- JWT missing, invalid, expired and wrong-role cases.
- Cross-user data access and administrator-only actions.
- Artist and track CRUD.
- Upload type/size/signature validation and path safety.
- Duplicate fingerprints and moderation transitions.
- Streaming range requests and missing files.
- Database failures and concurrent requests.

## Integration checks
- Confirm the mobile app uses the intended API base URL and sends bearer tokens.
- Confirm user/session identity is consistent between client and server.
- Verify upload completion, server scan status, feed visibility and playback URL.
- Test offline behavior and retry/idempotency.

## Release gate
Record commit SHA, runtime versions, test output, device/browser matrix, API environment and artifact checksums. CI run #224 passed backend upload-validation tests, Dart analysis, Flutter tests, Android release APK build and artifact upload. A successful build alone is not a production release.
