import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/application/auth_providers.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/meeting_detail/presentation/screens/meeting_detail_screen.dart';
import '../../features/meetings/presentation/screens/meeting_history_screen.dart';
import '../../features/recording/presentation/screens/recording_screen.dart';
import '../../features/voice_library/presentation/screens/voice_library_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authListenable = _AuthStatusListenable(ref);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: authListenable,
    redirect: (context, state) {
      final status = ref.read(authControllerProvider).status;
      final location = state.matchedLocation;

      final publicRoutes = {'/onboarding', '/login', '/register', '/forgot-password'};

      if (status == AuthStatus.unknown) {
        return location == '/splash' ? null : '/splash';
      }
      if (status == AuthStatus.authenticated) {
        return (location == '/splash' || publicRoutes.contains(location)) ? '/dashboard' : null;
      }
      // unauthenticated
      if (location == '/splash' || !publicRoutes.contains(location) && location != '/dashboard') {
        return '/onboarding';
      }
      if (location == '/dashboard') return '/onboarding';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
      GoRoute(path: '/onboarding', builder: (context, state) => const OnboardingScreen()),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/register', builder: (context, state) => const RegisterScreen()),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(path: '/dashboard', builder: (context, state) => const DashboardScreen()),
      GoRoute(path: '/recording', builder: (context, state) => const RecordingScreen()),
      GoRoute(path: '/meetings', builder: (context, state) => const MeetingHistoryScreen()),
      GoRoute(
        path: '/meetings/:id',
        builder: (context, state) =>
            MeetingDetailScreen(localMeetingId: state.pathParameters['id']!),
      ),
      GoRoute(path: '/voice-library', builder: (context, state) => const VoiceLibraryScreen()),
    ],
  );
});

class _AuthStatusListenable extends ChangeNotifier {
  _AuthStatusListenable(this._ref) {
    _ref.listen(authControllerProvider, (previous, next) {
      if (previous?.status != next.status) notifyListeners();
    });
  }

  final Ref _ref;
}
