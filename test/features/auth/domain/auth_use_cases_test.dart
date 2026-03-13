import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:upskil_ai/core/error/failures.dart';
import 'package:upskil_ai/features/auth/domain/entities/user_entity.dart';
import 'package:upskil_ai/features/auth/domain/repositories/auth_repository.dart';
import 'package:upskil_ai/features/auth/domain/usecases/sign_in_with_email.dart';
import 'package:upskil_ai/features/auth/domain/usecases/sign_up_with_email.dart';
import 'package:upskil_ai/features/auth/domain/usecases/sign_in_with_google.dart';
import 'package:upskil_ai/features/auth/domain/usecases/sign_in_with_apple.dart';
import 'package:upskil_ai/features/auth/domain/usecases/sign_in_with_github.dart';
import 'package:upskil_ai/features/auth/domain/usecases/sign_out.dart';
import 'package:upskil_ai/features/auth/domain/usecases/send_password_reset_email.dart';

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

  setUp(() => repo = MockAuthRepository());

  group('SignInWithEmail', () {
    test('returns user on success', () async {
      when(() => repo.signInWithEmail(email: 'a@b.com', password: 'pass'))
          .thenAnswer((_) async => (_user, null));
      final uc = SignInWithEmail(repo);
      final (user, failure) = await uc(email: 'a@b.com', password: 'pass');
      expect(user, _user);
      expect(failure, isNull);
    });

    test('returns failure on error', () async {
      when(() => repo.signInWithEmail(email: 'a@b.com', password: 'bad'))
          .thenAnswer((_) async => (null, const AuthFailure('wrong-password')));
      final uc = SignInWithEmail(repo);
      final (user, failure) = await uc(email: 'a@b.com', password: 'bad');
      expect(user, isNull);
      expect(failure, isA<AuthFailure>());
    });
  });

  group('SignUpWithEmail', () {
    test('returns user on success', () async {
      when(() => repo.signUpWithEmail(
            email: 'a@b.com',
            password: 'pass',
            displayName: 'Alice',
          )).thenAnswer((_) async => (_user, null));
      final uc = SignUpWithEmail(repo);
      final (user, failure) =
          await uc(email: 'a@b.com', password: 'pass', displayName: 'Alice');
      expect(user, _user);
      expect(failure, isNull);
    });
  });

  group('SignInWithGoogle', () {
    test('delegates to repository', () async {
      when(() => repo.signInWithGoogle())
          .thenAnswer((_) async => (_user, null));
      final uc = SignInWithGoogle(repo);
      final (user, _) = await uc();
      expect(user, _user);
    });
  });

  group('SignInWithApple', () {
    test('delegates to repository', () async {
      when(() => repo.signInWithApple())
          .thenAnswer((_) async => (_user, null));
      final uc = SignInWithApple(repo);
      final (user, _) = await uc();
      expect(user, _user);
    });
  });

  group('SignInWithGitHub', () {
    test('delegates to repository', () async {
      when(() => repo.signInWithGitHub())
          .thenAnswer((_) async => (_user, null));
      final uc = SignInWithGitHub(repo);
      final (user, _) = await uc();
      expect(user, _user);
    });
  });

  group('SignOut', () {
    test('returns null failure on success', () async {
      when(() => repo.signOut()).thenAnswer((_) async => null);
      final uc = SignOut(repo);
      final failure = await uc();
      expect(failure, isNull);
    });
  });

  group('SendPasswordResetEmail', () {
    test('delegates to repository', () async {
      when(() => repo.sendPasswordResetEmail('a@b.com'))
          .thenAnswer((_) async => null);
      final uc = SendPasswordResetEmail(repo);
      final failure = await uc('a@b.com');
      expect(failure, isNull);
    });
  });
}
