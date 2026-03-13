import 'package:flutter_test/flutter_test.dart';
import 'package:upskil_ai/core/constants/app_routes.dart';

void main() {
  group('AppRoutes', () {
    test('splash is /splash', () => expect(AppRoutes.splash, '/splash'));
    test('welcome is /welcome', () => expect(AppRoutes.welcome, '/welcome'));
    test('login is /login', () => expect(AppRoutes.login, '/login'));
    test('signup is /signup', () => expect(AppRoutes.signup, '/signup'));
    test('assessment is /assessment', () => expect(AppRoutes.assessment, '/assessment'));
    test('home is /home', () => expect(AppRoutes.home, '/home'));
  });

  group('CareerSkillMap', () {
    test('has at least 5 career tracks', () => expect(CareerSkillMap.tracks.length, greaterThanOrEqualTo(5)));
    test('each track has a non-empty skill list', () {
      for (final entry in CareerSkillMap.tracks.entries) {
        expect(entry.value, isNotEmpty, reason: '${entry.key} must have skills');
      }
    });
  });
}
