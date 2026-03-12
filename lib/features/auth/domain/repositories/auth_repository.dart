import 'package:upskil_ai/core/error/failures.dart';
import 'package:upskil_ai/features/auth/domain/entities/user_entity.dart';

abstract interface class AuthRepository {
  Stream<UserEntity?> get authStateChanges;

  Future<(UserEntity?, Failure?)> signInWithEmail({
    required String email,
    required String password,
  });

  Future<(UserEntity?, Failure?)> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
  });

  Future<(UserEntity?, Failure?)> signInWithGoogle();

  Future<(UserEntity?, Failure?)> signInWithApple();

  Future<(UserEntity?, Failure?)> signInWithGitHub();

  Future<Failure?> signOut();

  Future<Failure?> sendPasswordResetEmail(String email);

  Future<(UserEntity?, Failure?)> refreshCurrentUser();
}
