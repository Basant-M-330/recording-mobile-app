// Real end-to-end flow: onboarding -> register -> auto-login -> dashboard.
// Runs the actual app widget tree on a real device/simulator against a
// real running backend (apiBaseUrl in assets/config/app_config.json must
// point at one -- see README.md's "Integration tests" section). Nothing
// here is mocked: a failure here means the real HTTP calls, real GoRouter
// redirects, and real Riverpod auth state did not behave as expected, not
// that a fake was misconfigured.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:meetmind/app/app.dart';
import 'package:meetmind/core/config/app_config.dart';

import 'test_helpers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('register a new account and land on the dashboard', (tester) async {
    await AppConfig.load();
    await tester.pumpWidget(const ProviderScope(child: MeetMindApp()));

    // A prior test run's session may still be in secure storage; start
    // from a known logged-out state regardless.
    await ensureLoggedOut(tester);
    expect(find.text('Record every meeting'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);

    await tester.tap(find.text('Sign up'));
    await tester.pumpAndSettle();
    expect(find.text('Create your account'), findsOneWidget);

    // `.test`/`.example` reserved TLDs are rejected by the backend's email
    // validation (email-validator flags them as special-use domains) --
    // example.com is itself reserved by RFC 2606 but, unlike .test, isn't
    // flagged, so it's what the backend's own tests use too.
    final uniqueEmail =
        'integration-test-${DateTime.now().millisecondsSinceEpoch}@example.com';
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Integration Test User');
    await tester.enterText(fields.at(1), uniqueEmail);
    await tester.enterText(fields.at(2), 'a-real-password-123');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create account'));

    // Real network round trips (register, then login, then fetch-current-
    // user) against a real backend -- give them real time, not a fixed pump.
    await tester.pumpAndSettle(const Duration(seconds: 15));

    expect(
      find.text('MeetMind AI'),
      findsOneWidget,
      reason:
          'Expected the dashboard app bar after a real register+login round '
          'trip. If this fails, check that the backend at the configured '
          'apiBaseUrl (assets/config/app_config.json) is actually reachable '
          'from the device/simulator.',
    );
  });
}
