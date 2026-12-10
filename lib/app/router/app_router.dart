import 'package:astralia/features/home/presentation/home_screen.dart';
import 'package:astralia/features/horoscope/presentation/horoscope_screen.dart';
import 'package:astralia/features/tarot/presentation/tarot_screen.dart';
import 'package:astralia/features/tarot/presentation/tarot_reading_screen.dart';
import 'package:astralia/features/universe/presentation/universe_screen.dart';
import 'package:astralia/features/profile/presentation/profile_screen.dart';
import 'package:astralia/core/widgets/app_shell.dart';
import 'package:astralia/features/onboarding/presentation/onboarding_screen.dart';
import 'package:astralia/features/splash/presentation/splash_screen.dart';
import 'package:astralia/features/compatibility/presentation/compatibility_screen.dart';
import 'package:astralia/features/numerology/presentation/numerology_screen.dart';
import 'package:astralia/features/moon_calendar/presentation/moon_calendar_screen.dart';
import 'package:astralia/features/birth_chart/presentation/birth_chart_screen.dart';
import 'package:astralia/features/journal/presentation/journal_screen.dart';
import 'package:astralia/features/profile/presentation/profile_edit_screen.dart';
import 'package:astralia/features/settings/presentation/notifications_screen.dart';
import 'package:astralia/features/settings/presentation/legal_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/tarot/reading/:mode',
        builder: (context, state) =>
            TarotReadingScreen(mode: state.pathParameters['mode'] ?? 'three'),
      ),
      GoRoute(
        path: '/universe/moon',
        builder: (context, state) => const MoonCalendarScreen(),
      ),
      GoRoute(
        path: '/universe/numerology',
        builder: (context, state) => const NumerologyScreen(),
      ),
      GoRoute(
        path: '/universe/compatibility',
        builder: (context, state) => const CompatibilityScreen(),
      ),
      GoRoute(
        path: '/universe/birth-chart',
        builder: (context, state) => const BirthChartScreen(),
      ),
      GoRoute(
        path: '/journal',
        builder: (context, state) => const JournalScreen(),
      ),
      GoRoute(
        path: '/profile/edit',
        builder: (context, state) => const ProfileEditScreen(),
      ),
      GoRoute(
        path: '/profile/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/profile/privacy',
        builder: (context, state) => const LegalScreen(terms: false),
      ),
      GoRoute(
        path: '/profile/terms',
        builder: (context, state) => const LegalScreen(terms: true),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/horoscope',
                builder: (context, state) => const HoroscopeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/tarot',
                builder: (context, state) => const TarotScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/universe',
                builder: (context, state) => const UniverseScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
