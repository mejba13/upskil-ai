import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:upskil_ai/core/constants/app_routes.dart';
import 'package:upskil_ai/core/router/app_shell.dart';
import 'package:upskil_ai/features/auth/presentation/notifiers/auth_notifier.dart';
import 'package:upskil_ai/features/auth/presentation/screens/login_screen.dart';
import 'package:upskil_ai/features/auth/presentation/screens/signup_screen.dart';
import 'package:upskil_ai/features/home/presentation/screens/home_screen.dart';
import 'package:upskil_ai/features/home/presentation/screens/learn_screen.dart';
import 'package:upskil_ai/features/home/presentation/screens/profile_screen.dart';
import 'package:upskil_ai/features/lessons/presentation/screens/lesson_screen.dart';
import 'package:upskil_ai/features/lessons/presentation/screens/quiz_screen.dart';
import 'package:upskil_ai/features/onboarding/presentation/screens/assessment_screen.dart';
import 'package:upskil_ai/features/onboarding/presentation/screens/splash_screen.dart';
import 'package:upskil_ai/features/onboarding/presentation/screens/welcome_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  // Bridge Riverpod auth state changes to GoRouter's refreshListenable
  final listenable = ValueNotifier<int>(0);
  ref.listen(authNotifierProvider, (_, __) => listenable.value++);
  ref.onDispose(listenable.dispose);

  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: listenable,
    redirect: (context, state) {
      final authState = ref.read(authNotifierProvider);
      final isLoading = authState.isLoading;
      final user = authState.valueOrNull;

      // Don't redirect while loading
      if (isLoading) return null;

      final location = state.uri.toString();
      final onPublicRoute = location == AppRoutes.splash ||
          location == AppRoutes.welcome ||
          location == AppRoutes.login ||
          location == AppRoutes.signup;

      if (user == null) {
        // Not signed in — allow public routes
        if (onPublicRoute) return null;
        return AppRoutes.welcome;
      }

      // Signed in but onboarding not complete
      if (user.isNewUser && location != AppRoutes.assessment) {
        return AppRoutes.assessment;
      }

      // Signed in and onboarding complete — send to home if on public route
      if (!user.isNewUser && onPublicRoute) {
        return AppRoutes.home;
      }

      return null;
    },
    routes: [
      // Public / onboarding routes (no shell)
      GoRoute(
        path: AppRoutes.splash,
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (_, __) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.signup,
        builder: (_, __) => const SignupScreen(),
      ),
      GoRoute(
        path: AppRoutes.assessment,
        builder: (_, __) => const AssessmentScreen(),
      ),

      // Shell routes (with bottom nav)
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) =>
            AppShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.home,
              builder: (_, __) => const HomeScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.learn,
              builder: (_, __) => const LearnScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.profile,
              builder: (_, __) => const ProfileScreen(),
            ),
          ]),
        ],
      ),

      // Quiz route (outside shell, full-screen)
      GoRoute(
        path: AppRoutes.quiz, // '/quiz/:id'
        builder: (context, state) {
          final lessonId = state.pathParameters['id']!;
          return QuizScreen(lessonId: lessonId);
        },
      ),

      // Lesson route (outside shell, full-screen)
      GoRoute(
        path: AppRoutes.lesson, // '/lesson/:id'
        builder: (context, state) {
          final lessonId = state.pathParameters['id']!;
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return LessonScreen(
            lessonId: lessonId,
            track: extra['track'] as String? ?? 'flutter',
            skill: extra['skill'] as String? ?? 'basics',
            index: extra['index'] as int? ?? 0,
            experienceLevel:
                extra['experienceLevel'] as String? ?? 'beginner',
          );
        },
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
