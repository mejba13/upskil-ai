import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:upskil_ai/core/constants/app_routes.dart';
import 'package:upskil_ai/core/router/app_shell.dart';
import 'package:upskil_ai/features/auth/domain/entities/user_entity.dart';
import 'package:upskil_ai/features/auth/presentation/notifiers/auth_notifier.dart';
import 'package:upskil_ai/features/auth/presentation/screens/login_screen.dart';
import 'package:upskil_ai/features/auth/presentation/screens/signup_screen.dart';
import 'package:upskil_ai/features/home/presentation/screens/home_screen.dart';
import 'package:upskil_ai/features/learn/presentation/screens/learn_screen.dart';
import 'package:upskil_ai/features/lessons/presentation/screens/lesson_screen.dart';
import 'package:upskil_ai/features/lessons/presentation/screens/quiz_screen.dart';
import 'package:upskil_ai/features/onboarding/presentation/screens/assessment_screen.dart';
import 'package:upskil_ai/features/onboarding/presentation/screens/splash_screen.dart';
import 'package:upskil_ai/features/onboarding/presentation/screens/welcome_screen.dart';
import 'package:upskil_ai/features/profile/presentation/screens/profile_screen.dart';

/// Pure function for redirect logic — testable without GoRouter.
String? computeRedirect({
  required UserEntity? user,
  required bool isLoading,
  required String location,
}) {
  if (isLoading) return null;

  final onPublicRoute = location == AppRoutes.splash ||
      location == AppRoutes.welcome ||
      location == AppRoutes.login ||
      location == AppRoutes.signup;

  if (user == null) {
    if (onPublicRoute) return null;
    return AppRoutes.welcome;
  }

  // Signed in but onboarding not complete
  if (user.isNewUser && location != AppRoutes.assessment) {
    return AppRoutes.assessment;
  }

  // Signed in and onboarding complete — redirect away from assessment
  if (!user.isNewUser && location == AppRoutes.assessment) {
    return AppRoutes.home;
  }

  // Signed in and onboarding complete — redirect away from public routes
  if (!user.isNewUser && onPublicRoute) {
    return AppRoutes.home;
  }

  return null;
}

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
      return computeRedirect(
        user: authState.valueOrNull,
        isLoading: authState.isLoading,
        location: state.uri.toString(),
      );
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
