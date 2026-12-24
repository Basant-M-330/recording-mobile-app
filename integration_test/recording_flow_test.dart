// Real end-to-end flow: register -> record a real short clip on-device ->
// stop & save -> appears in meeting history -> syncs to the real backend
// (confirmed by the meeting-detail screen no longer showing the
// "hasn't finished syncing yet" placeholder). Nothing here is mocked: the
// `record` package talks to the real platform recorder (the iOS Simulator
// has no real microphone, so the captured audio is effectively silence,
// but the recorder APIs, file I/O, and the whole upload pipeline are real).
//
// KNOWN ISSUE (iOS Simulator, unresolved as of Phase 6): this test (and, on
// this environment, even the simpler auth_flow_test) reproducibly hangs.
// The actual cause is more fundamental than first suspected: the iOS
// Simulator shows a real "would like to access the Microphone" dialog
// within ~3 seconds of the app launching -- before any Flutter frame
// renders, and before any UI tap -- and it does this on every launch
// regardless of `xcrun simctl privacy <device-id> grant microphone
// com.meetmind.enpointe`, even though that grant is confirmed to have
// taken effect in the simulator's own TCC.db (auth_value=2, "Allowed").
// Nothing in this app's Dart code requests microphone access at startup
// (the only `hasPermission()`/`start()` call sites are inside the
// recording-start flow, not app init), so this is either a native
// plugin/engine-level audio-session touch at launch, or a bug specific to
// this Simulator/Xcode runtime combination -- not confirmed which.
//
// Tried and ruled out:
// - A dedicated `RunnerUITests` Xcode UI Testing Bundle target (see
//   ios/RunnerUITests/RunnerUITests.swift) registering
//   `addUIInterruptionMonitor` and attaching to the already-running app via
//   `XCUIApplication().activate()` while `flutter test` drives the actual
//   test in a separate process. Built and run successfully, polled
//   continuously via real element-existence queries (required -- `.wait(
//   for:)` does not trigger interruption-monitor checks), but never
//   dismissed the dialog: attaching to a process that XCTest itself did not
//   launch does not grant the automation session the alert needs.
// - The same monitor with `XCUIApplication().launch()` instead (so the
//   UI test target is the actual launcher): confirmed via a live TCC log
//   capture that the mic-permission request never even fired in that launch
//   path within a 180s window, so this is inconclusive, not a fix -- and it
//   can't drive this Dart test anyway without the full
//   `INTEGRATION_TEST_IOS_RUNNER` Unit Testing Bundle wiring, which isn't
//   set up.
// - System load as the cause: reproduced identically at load averages of
//   both ~65 and ~4.
//
// Not run in CI for the same reason the auth-only integration test isn't
// (see mobile/README.md).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:meetmind/app/app.dart';
import 'package:meetmind/core/config/app_config.dart';

import 'test_helpers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('record, save, and sync a meeting to the real backend', (tester) async {
    await AppConfig.load();
    await tester.pumpWidget(const ProviderScope(child: MeetMindApp()));

    // A prior test run's session may still be in secure storage; start
    // from a known logged-out state regardless.
    await ensureLoggedOut(tester);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign up'));
    await tester.pumpAndSettle();

    final uniqueEmail =
        'recording-flow-test-${DateTime.now().millisecondsSinceEpoch}@example.com';
    final registerFields = find.byType(TextFormField);
    await tester.enterText(registerFields.at(0), 'Recording Flow Test User');
    await tester.enterText(registerFields.at(1), uniqueEmail);
    await tester.enterText(registerFields.at(2), 'a-real-password-123');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle(const Duration(seconds: 15));
    expect(find.text('MeetMind AI'), findsOneWidget, reason: 'Expected the dashboard.');

    await tester.tap(find.text('Start meeting'));
    await tester.pumpAndSettle();
    expect(find.text('Record meeting'), findsOneWidget);

    // No title prompt anymore (see docs/implementation_plan.md): opening
    // this screen starts recording on its own. The permission check +
    // repository call + native recorder start are all async and don't
    // themselves drive Flutter frames; give them real time to complete
    // rather than assuming one pump is enough.
    await tester.pumpAndSettle(const Duration(seconds: 5));

    // Record for real for a few seconds -- real wall-clock time, not a
    // pumped duration, since the platform recorder runs independently of
    // the Flutter frame clock.
    await Future<void>.delayed(const Duration(seconds: 3));
    await tester.pump();

    await tester.tap(find.text('Stop & save'));
    await tester.pumpAndSettle(const Duration(seconds: 10));

    // Back on the dashboard after saving.
    expect(find.text('MeetMind AI'), findsOneWidget);

    await tester.tap(find.text('See all'));
    await tester.pumpAndSettle();
    // No custom title to search for anymore -- every meeting starts out
    // "Untitled meeting" until the AI pipeline names it (see
    // docs/implementation_plan.md), so there may be several from earlier
    // runs. The list orders newest first, so the one just recorded is the
    // first match.
    final recordedMeeting = find.text('Untitled meeting');
    expect(recordedMeeting, findsAtLeastNWidgets(1), reason: 'The recorded meeting should be in history.');

    // Give the upload queue's real periodic tick (every 30s) a real chance
    // to drain to the real backend before checking sync status.
    await Future<void>.delayed(const Duration(seconds: 35));
    await tester.pumpAndSettle(const Duration(seconds: 10));

    await tester.tap(recordedMeeting.first);
    await tester.pumpAndSettle(const Duration(seconds: 10));

    expect(
      find.textContaining("hasn't finished syncing yet"),
      findsNothing,
      reason:
          'Expected the meeting to have synced to the real backend (registered a '
          'backend meeting id) within 35s of the upload queue\'s periodic tick. '
          'If this fails, check the backend is reachable and its logs for the '
          'POST /meetings call.',
    );
  });
}
