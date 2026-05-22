import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/shared.dart';

import 'features/auth/onboarding_screen.dart';
import 'features/home/home_screen.dart';
import 'features/chat/chat_screen.dart';
import 'features/calls/schedule_screen.dart';
import 'features/calls/call_screen.dart';
import 'features/sessions/sessions_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/onboarding',
    redirect: (context, state) {
      final isAuth = authState != null;
      final isGoingToOnboarding = state.matchedLocation == '/onboarding';

      if (!isAuth && !isGoingToOnboarding) return '/onboarding';
      if (isAuth && isGoingToOnboarding) return '/home';

      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/chat',
        builder: (context, state) => const ChatScreen(),
      ),
      GoRoute(
        path: '/schedule',
        builder: (context, state) => const ScheduleScreen(),
      ),
      GoRoute(
        path: '/call',
        builder: (context, state) {
          final roomId = state.extra as String?;
          return CallScreen(roomId: roomId ?? '');
        },
      ),
      GoRoute(
        path: '/sessions',
        builder: (context, state) => const SessionsScreen(),
      ),
    ],
  );
});
