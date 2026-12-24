// Phase 1 smoke tests for the auth UI shell. Full authenticated-flow
// integration tests (real backend + secure storage) land in Phase 6 per
// docs/implementation_plan.md.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:meetmind/core/theme/app_theme.dart';
import 'package:meetmind/features/auth/presentation/screens/login_screen.dart';
import 'package:meetmind/features/auth/presentation/screens/onboarding_screen.dart';

void main() {
  testWidgets('Onboarding shows the first page', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.dark, home: const OnboardingScreen()),
    );

    expect(find.text('Record every meeting'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
  });

  testWidgets('Login form validates empty fields without hitting the network', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: LoginScreen()),
      ),
    );

    await tester.tap(find.widgetWithText(ElevatedButton, 'Log in'));
    await tester.pump();

    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Password must be at least 8 characters'), findsOneWidget);
  });
}
