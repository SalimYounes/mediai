import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

// Import screens
import 'package:mediai/features/splash/presentation/splash_screen.dart';
import 'package:mediai/features/onboarding/presentation/onboarding_screen.dart';
import 'package:mediai/features/home/presentation/home_screen.dart';
import 'package:mediai/features/consultation/presentation/consultation_form_screen.dart';
import 'package:mediai/features/consultation/presentation/analyzing_screen.dart';
import 'package:mediai/features/consultation/presentation/result_screen.dart';
import 'package:mediai/features/consultation/domain/models/diagnosis_result.dart';
import 'package:mediai/features/history/presentation/history_screen.dart';
import 'package:mediai/features/profile/presentation/profile_screen.dart';
import 'package:mediai/features/chat/presentation/chat_screen.dart';
import 'package:mediai/shared/widgets/app_shell.dart';
import 'package:mediai/features/auth/providers/auth_provider.dart';
import 'package:mediai/features/auth/presentation/login_screen.dart';
import 'package:mediai/features/auth/presentation/signup_screen.dart';
import 'package:mediai/features/emergency/presentation/emergency_screen.dart';
import 'package:mediai/features/settings/presentation/settings_screen.dart';
import 'package:mediai/features/reminders/presentation/reminders_screen.dart';
import 'package:mediai/features/health_score/presentation/health_score_screen.dart';
import 'package:mediai/features/weight/presentation/weight_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'root');
final GlobalKey<NavigatorState> _shellNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'shell');

/// Provider so app.dart can ref.watch(appRouterProvider).
final appRouterProvider = Provider<GoRouter>((ref) {
  final authStream = ref.watch(authStateProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    redirect: (context, state) {
      // User session checking via Firebase authStateChanges stream
      final user = authStream.valueOrNull;
      final loggingIn = state.uri.path == '/login' || state.uri.path == '/signup';
      final inSplash = state.uri.path == '/splash';
      final inOnboarding = state.uri.path == '/onboarding';

      if (authStream.isLoading) return null;

      // Skip login if session exists (user requested data isolation routing)
      if (user != null && loggingIn) return '/home';

      // Always require login if unauthenticated unless splashing/onboarding
      if (user == null && !loggingIn && !inSplash && !inOnboarding) {
        return '/login';
      }

      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: '/splash',
        builder: (BuildContext context, GoRouterState state) =>
            const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (BuildContext context, GoRouterState state) =>
            const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (BuildContext context, GoRouterState state) =>
            const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        builder: (BuildContext context, GoRouterState state) =>
            const SignupScreen(),
      ),
      GoRoute(
        path: '/analyzing',
        builder: (BuildContext context, GoRouterState state) =>
            const AnalyzingScreen(),
      ),
      GoRoute(
        path: '/result',
        builder: (BuildContext context, GoRouterState state) {
          final diagnosis = state.extra as DiagnosisResult;
          return ResultScreen(diagnosis: diagnosis);
        },
      ),
      GoRoute(
        path: '/emergency',
        builder: (BuildContext context, GoRouterState state) =>
            const EmergencyScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (BuildContext context, GoRouterState state) =>
            const SettingsScreen(),
      ),
      // ShellRoute for Bottom Navigation
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (BuildContext context, GoRouterState state, Widget child) {
          return AppShell(child: child);
        },
        routes: <RouteBase>[
          GoRoute(
            path: '/home',
            builder: (BuildContext context, GoRouterState state) =>
                const HomeScreen(),
          ),
          GoRoute(
            path: '/consultation',
            builder: (BuildContext context, GoRouterState state) =>
                const ConsultationFormScreen(),
          ),
          GoRoute(
            path: '/chat',
            builder: (BuildContext context, GoRouterState state) =>
                const ChatScreen(),
          ),
          GoRoute(
            path: '/history',
            builder: (BuildContext context, GoRouterState state) =>
                const HistoryScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (BuildContext context, GoRouterState state) {
                  if (state.extra is Map<String, dynamic>) {
                    final extra = state.extra as Map<String, dynamic>;
                    return ResultScreen(
                      diagnosis: extra['diagnosis'] as DiagnosisResult,
                      isSaved: true,
                      savedAt: DateTime.parse(extra['savedAt'] as String),
                    );
                  }
                  final diagnosis = state.extra as DiagnosisResult;
                  return ResultScreen(
                    diagnosis: diagnosis,
                    isSaved: true,
                  );
                },
              ),
            ],
          ),
          GoRoute(
            path: '/profile',
            builder: (BuildContext context, GoRouterState state) =>
                const ProfileScreen(),
          ),
          GoRoute(
            path: '/reminders',
            builder: (BuildContext context, GoRouterState state) =>
                const RemindersScreen(),
          ),
          GoRoute(
            path: '/health_score',
            builder: (BuildContext context, GoRouterState state) =>
                const HealthScoreScreen(),
          ),
          GoRoute(
            path: '/weight',
            builder: (BuildContext context, GoRouterState state) =>
                const WeightScreen(),
          ),
        ],
      ),
    ],
  );
});
