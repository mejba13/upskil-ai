import 'package:flutter_test/flutter_test.dart';
import 'package:upskil_ai/core/constants/app_routes.dart';
import 'package:upskil_ai/core/router/app_router.dart';
import 'package:upskil_ai/features/auth/domain/entities/user_entity.dart';

void main() {
  group('computeRedirect', () {
    const onboardedUser = UserEntity(
      uid: 'u1',
      email: 'a@b.com',
      isEmailVerified: true,
      isOnboardingComplete: true,
    );
    const newUser = UserEntity(
      uid: 'u2',
      email: 'b@c.com',
      isEmailVerified: false,
      isOnboardingComplete: false,
    );

    test('returns null while loading', () {
      expect(
        computeRedirect(
            user: null, isLoading: true, location: AppRoutes.home),
        isNull,
      );
    });

    test('unauthenticated user on public route is not redirected', () {
      expect(
        computeRedirect(
            user: null, isLoading: false, location: AppRoutes.welcome),
        isNull,
      );
    });

    test('unauthenticated user on protected route redirects to /welcome', () {
      expect(
        computeRedirect(
            user: null, isLoading: false, location: AppRoutes.home),
        AppRoutes.welcome,
      );
    });

    test('unauthenticated user at /assessment redirects to /welcome', () {
      expect(
        computeRedirect(
            user: null, isLoading: false, location: AppRoutes.assessment),
        AppRoutes.welcome,
      );
    });

    test('new user at /home redirects to /assessment', () {
      expect(
        computeRedirect(
            user: newUser, isLoading: false, location: AppRoutes.home),
        AppRoutes.assessment,
      );
    });

    test('onboarded user at /assessment redirects to /home', () {
      expect(
        computeRedirect(
            user: onboardedUser,
            isLoading: false,
            location: AppRoutes.assessment),
        AppRoutes.home,
      );
    });

    test('onboarded user at /home is not redirected', () {
      expect(
        computeRedirect(
            user: onboardedUser,
            isLoading: false,
            location: AppRoutes.home),
        isNull,
      );
    });

    test('onboarded user on public route redirects to /home', () {
      expect(
        computeRedirect(
            user: onboardedUser,
            isLoading: false,
            location: AppRoutes.welcome),
        AppRoutes.home,
      );
    });
  });
}
