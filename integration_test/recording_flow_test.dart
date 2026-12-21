// Real end-to-end flow: register -> record a real short clip on-device ->
// stop & save -> appears in meeting history -> syncs to the real backend
// (confirmed by the meeting-detail screen no longer showing the
// "hasn't finished syncing yet" placeholder). Nothing here is mocked: the
// `record` package talks to the real platform recorder (the iOS Simulator
// has no real microphone, so the captured audio is effectively silence,
// but the recorder APIs, file I/O, and the whole upload pipeline are real).
//
// KNOWN ISSUE (iOS Simulator, unresolved as of Phase 6): this test
// reproducibly hangs forever at the "Start recording" tap, even with
// `xcrun simctl privacy <device-id> grant microphone com.meetmind.ai.mobile`
// run immediately beforehand and confirmed via the simulator's own TCC log
// (`log stream --predicate 'subsystem CONTAINS "TCC"'`) that a real
// permission-prompt dialog is still being raised. `flutter test` on iOS
// runs the app inside an XCTest-hosted runner rather than launching
// Runner.app directly the way `flutter run` does, and the mic-permission
// grant does not appear to reach whatever process/bundle identity that
// runner actually requests under -- a native UI interruption monitor
// (XCUIApplication's `addUIInterruptionMonitor`) in the iOS test host is
// the usual fix for this class of problem, and isn't set up here. Ruled
// out as a false alarm from system load: reproduced identically both
// under a load average of 65 and a clean load average of ~4. This test is
// otherwise correct (it was written and dry-run up to this exact point
// successfully) and should pass once the permission-dialog handling is
// fixed; it is not run in CI for the same reason the auth-only
// integration test isn't (see mobile/README.md).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mobile/app/app.dart';

import 'test_helpers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('record, save, and sync a meeting to the real backend', (tester) async {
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

    final meetingTitle = 'Integration test meeting ${DateTime.now().millisecondsSinceEpoch}';
    await tester.enterText(find.byType(TextField), meetingTitle);
    await tester.tap(find.text('Start recording'));
    // The permission check + repository call + native recorder start are
    // all async and don't themselves drive Flutter frames; give them real
    // time to complete rather than assuming one pump is enough.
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
    expect(find.text(meetingTitle), findsOneWidget, reason: 'The recorded meeting should be in history.');

    // Give the upload queue's real periodic tick (every 30s) a real chance
    // to drain to the real backend before checking sync status.
    await Future<void>.delayed(const Duration(seconds: 35));
    await tester.pumpAndSettle(const Duration(seconds: 10));

    await tester.tap(find.text(meetingTitle));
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
