import 'package:upskil_ai/core/error/failures.dart';
import 'package:upskil_ai/features/auth/data/datasources/firebase_auth_datasource.dart';
import 'package:upskil_ai/features/auth/domain/entities/user_entity.dart';
import 'package:upskil_ai/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._dataSource);
  final FirebaseAuthDataSource _dataSource;

  @override
  Stream<UserEntity?> get authStateChanges =>
      _dataSource.authStateChanges.map((m) => m?.toEntity());

  @override
  Future<(UserEntity?, Failure?)> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final (model, failure) =
        await _dataSource.signInWithEmail(email: email, password: password);
    return (model?.toEntity(), failure);
  }

  @override
  Future<(UserEntity?, Failure?)> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    final (model, failure) = await _dataSource.signUpWithEmail(
      email: email,
      password: password,
      displayName: displayName,
    );
    return (model?.toEntity(), failure);
  }

  @override
  Future<(UserEntity?, Failure?)> signInWithGoogle() async {
    final (model, failure) = await _dataSource.signInWithGoogle();
    return (model?.toEntity(), failure);
  }

  @override
  Future<(UserEntity?, Failure?)> signInWithApple() async {
    final (model, failure) = await _dataSource.signInWithApple();
    return (model?.toEntity(), failure);
  }

  @override
  Future<(UserEntity?, Failure?)> signInWithGitHub() async {
    final (model, failure) = await _dataSource.signInWithGitHub();
    return (model?.toEntity(), failure);
  }

  @override
  Future<Failure?> signOut() => _dataSource.signOut();

  @override
  Future<Failure?> sendPasswordResetEmail(String email) =>
      _dataSource.sendPasswordResetEmail(email);

  @override
  Future<(UserEntity?, Failure?)> refreshCurrentUser() async {
    final model = await _dataSource.fetchCurrentUser();
    if (model == null) return (null, const AuthFailure('no-current-user'));
    return (model.toEntity(), null);
  }
}
