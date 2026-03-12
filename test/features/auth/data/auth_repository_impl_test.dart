import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:mocktail/mocktail.dart';
import 'package:upskil_ai/core/error/failures.dart';
import 'package:upskil_ai/features/auth/data/datasources/firebase_auth_datasource.dart';
import 'package:upskil_ai/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:upskil_ai/features/auth/domain/entities/user_entity.dart';

class MockGoogleSignIn extends Mock implements GoogleSignIn {}

void main() {
  late MockFirebaseAuth mockAuth;
  late FakeFirebaseFirestore fakeFirestore;
  late MockGoogleSignIn mockGoogleSignIn;
  late FirebaseAuthDataSource dataSource;
  late AuthRepositoryImpl repo;

  setUp(() {
    mockAuth = MockFirebaseAuth();
    fakeFirestore = FakeFirebaseFirestore();
    mockGoogleSignIn = MockGoogleSignIn();
    when(() => mockGoogleSignIn.signOut())
        .thenAnswer((_) async => null);
    dataSource = FirebaseAuthDataSource(
      firebaseAuth: mockAuth,
      firestore: fakeFirestore,
      googleSignIn: mockGoogleSignIn,
    );
    repo = AuthRepositoryImpl(dataSource);
  });

  group('AuthRepositoryImpl', () {
    test('signUpWithEmail creates a new user and returns UserEntity', () async {
      final (user, failure) = await repo.signUpWithEmail(
        email: 'new@upskil.ai',
        password: 'P@ssw0rd!',
        displayName: 'Test Dev',
      );
      expect(failure, isNull);
      expect(user, isA<UserEntity>());
      expect(user!.email, 'new@upskil.ai');
      expect(user.isOnboardingComplete, isFalse);
    });

    test('signInWithEmail returns user after signup', () async {
      await repo.signUpWithEmail(
        email: 'sign@upskil.ai',
        password: 'P@ssw0rd!',
      );
      final (user, failure) = await repo.signInWithEmail(
        email: 'sign@upskil.ai',
        password: 'P@ssw0rd!',
      );
      expect(failure, isNull);
      expect(user, isA<UserEntity>());
    });

    test('signOut returns null failure', () async {
      final failure = await repo.signOut();
      expect(failure, isNull);
    });

    test('sendPasswordResetEmail returns null failure', () async {
      final failure = await repo.sendPasswordResetEmail('any@upskil.ai');
      expect(failure, isNull);
    });

    test('authStateChanges emits null when signed out', () async {
      final first = await repo.authStateChanges.first;
      expect(first, isNull);
    });

    test('refreshCurrentUser returns null when no user signed in', () async {
      final (user, failure) = await repo.refreshCurrentUser();
      expect(user, isNull);
      expect(failure, isA<AuthFailure>());
    });
  });
}
