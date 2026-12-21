# MeetMind AI — Mobile

Flutter app for MeetMind AI. The backend (API + AI pipeline + infra, plus
the full architecture/phase docs that cover this repo too) lives in the
sibling `meetmind-backend` repo.

## Getting started

```
flutter pub get
flutter run
```

By default the app points at `http://10.0.2.2:8000/api/v1` (the Android
emulator's alias for the host machine). Override it for other targets,
e.g. the iOS Simulator (which shares the host's network directly):

```
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1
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

  ```
  flutter test integration_test/auth_flow_test.dart \
    -d <device-id> \
    --dart-define=API_BASE_URL=<reachable-backend-url>
  ```

  Not run in CI (needs a live backend + a real device/simulator, neither
  of which CI provides here); run manually before a release. See
  `docs/implementation_plan.md` in the backend repo (Phase 6) for what's
  been verified this way so far and what hasn't.
