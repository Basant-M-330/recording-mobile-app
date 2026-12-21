# MeetMind AI — Mobile

Flutter app for MeetMind AI. The backend (API + AI pipeline + infra, plus
the full architecture/phase docs that cover this repo too) lives in the
sibling `meetmind-backend` repo.

## Getting started

```
flutter pub get
cp assets/config/app_config.example.json assets/config/app_config.json
flutter run
```

The backend base URL (and any other per-environment settings) comes from
`assets/config/app_config.json` — a bundled asset read once at startup,
not a `--dart-define` flag, so `flutter run`/`flutter build` need nothing
extra on the command line. It's gitignored (like the backend's `.env`),
so copy it from `app_config.example.json` once, as above, and edit it
locally; it defaults to `http://10.0.2.2:8000/api/v1` (the Android
emulator's alias for the host machine). Edit `apiBaseUrl` in your copy
for other targets, e.g. the iOS Simulator (which shares the host's
network directly):

```json
{
  "apiBaseUrl": "http://127.0.0.1:8000/api/v1"
}
```

## Tests

- **Unit/widget tests** (`flutter test`): fast, no backend needed —
  everything network-facing is faked. Run on every push/PR via
  `.github/workflows/ci.yml`.
- **Integration tests** (`integration_test/`): real end-to-end flows
  against the *real* app widget tree on a real device/simulator, hitting
  a *real* running backend — nothing mocked. Requires the backend stack
  up (`docker compose up -d` in the backend repo) and a device/simulator
  booted:

  Point `apiBaseUrl` in `assets/config/app_config.json` at a reachable
  backend first, then:

  ```
  flutter test integration_test/auth_flow_test.dart -d <device-id>
  ```

  Not run in CI (needs a live backend + a real device/simulator, neither
  of which CI provides here); run manually before a release. See
  `docs/implementation_plan.md` in the backend repo (Phase 6) for what's
  been verified this way so far and what hasn't.

  **iOS: `ios/RunnerUITests`.** A separate Xcode UI Testing Bundle target,
  built to attempt dismissing the real OS microphone-permission dialog
  that can block these tests on the Simulator (see the header comment in
  `integration_test/recording_flow_test.dart` for why `xcrun simctl
  privacy grant` isn't enough on its own). It is *not* run automatically —
  `flutter test` never touches it. To try it alongside a manual run:

  ```
  flutter build ios --config-only --simulator lib/main.dart  # Generated.xcconfig must point at a real file first
  cd ios && xcodebuild test-without-building \
    -workspace Runner.xcworkspace -scheme Runner \
    -destination "id=<device-id>" -only-testing:RunnerUITests &
  cd .. && flutter test integration_test/recording_flow_test.dart -d <device-id>
  ```

  As investigated during Phase 6, this did not reliably dismiss the
  dialog here (see that same header comment) — kept as a documented,
  working-but-unproven building block rather than removed.
