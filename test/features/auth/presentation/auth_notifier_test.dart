import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:upskil_ai/core/error/failures.dart';
import 'package:upskil_ai/features/auth/domain/entities/user_entity.dart';
import 'package:upskil_ai/features/auth/domain/repositories/auth_repository.dart';
import 'package:upskil_ai/features/auth/presentation/notifiers/auth_notifier.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

const _user = UserEntity(
  uid: 'u1',
  email: 'a@b.com',
  displayName: null,
  photoUrl: null,
  isEmailVerified: false,
  isOnboardingComplete: false,
  selectedCareerTrack: null,
  selectedSkills: [],
  experienceLevel: null,
  learningGoal: null,
  createdAt: null,
);

void main() {
  late MockAuthRepository repo;

  setUp(() {
    repo = MockAuthRepository();
    when(() => repo.authStateChanges)
        .thenAnswer((_) => const Stream.empty());
  });

  ProviderContainer makeContainer() => ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(repo),
        ],
      );

  group('AuthNotifier', () {
    test('initial state is loading', () async {
      final container = makeContainer();
      addTearDown(container.dispose);
      final state = container.read(authNotifierProvider);
      expect(state.isLoading, isTrue);
    });

    test('signInWithEmail success updates state to user', () async {
      when(() => repo.signInWithEmail(email: 'a@b.com', password: 'pass'))
          .thenAnswer((_) async => (_user, null));
      final container = makeContainer();
      addTearDown(container.dispose);
      await container.read(authNotifierProvider.notifier)
          .signInWithEmail(email: 'a@b.com', password: 'pass');
      final state = container.read(authNotifierProvider);
      expect(state.hasValue, isTrue);
      expect(state.value, _user);
    });

    test('signInWithEmail failure sets state to error', () async {
      when(() => repo.signInWithEmail(email: 'a@b.com', password: 'bad'))
          .thenAnswer((_) async => (null, const AuthFailure('wrong-password')));
      final container = makeContainer();
      addTearDown(container.dispose);
      await container.read(authNotifierProvider.notifier)
          .signInWithEmail(email: 'a@b.com', password: 'bad');
      final state = container.read(authNotifierProvider);
      expect(state.hasError, isTrue);
    });

    test('signOut clears user state', () async {
      when(() => repo.signOut()).thenAnswer((_) async => null);
      final container = makeContainer();
      addTearDown(container.dispose);
      await container.read(authNotifierProvider.notifier).signOut();
      final state = container.read(authNotifierProvider);
      expect(state.value, isNull);
    });

    test('refreshFromFirestore updates state from repository', () async {
      when(() => repo.refreshCurrentUser())
          .thenAnswer((_) async => (_user, null));
      final container = makeContainer();
      addTearDown(container.dispose);
      await container.read(authNotifierProvider.notifier).refreshFromFirestore();
      final state = container.read(authNotifierProvider);
      expect(state.value, _user);
    });
  });
}
