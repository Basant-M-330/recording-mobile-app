import 'package:flutter_test/flutter_test.dart';

/// Secure storage (iOS Keychain / Android Keystore) persists across
/// separate app launches on the same simulator/device, so a token saved by
/// an earlier integration test run is still there on the next one -- the
/// splash screen then restores that session and lands straight on the
/// dashboard instead of onboarding. Call this right after the first pump so
/// every test starts from a known, logged-out state regardless of what ran
/// before it.
Future<void> ensureLoggedOut(WidgetTester tester) async {
  await tester.pumpAndSettle(const Duration(seconds: 5));
  final logoutButton = find.byTooltip('Log out');
  if (logoutButton.evaluate().isNotEmpty) {
    await tester.tap(logoutButton);
    await tester.pumpAndSettle();
  }
}
