import 'package:upskil_ai/core/error/failures.dart';
import 'package:upskil_ai/features/auth/domain/entities/user_entity.dart';
import 'package:upskil_ai/features/auth/domain/repositories/auth_repository.dart';

class SignUpWithEmail {
  const SignUpWithEmail(this._repository);
  final AuthRepository _repository;

  Future<(UserEntity?, Failure?)> call({
    required String email,
    required String password,
    String? displayName,
  }) =>
      _repository.signUpWithEmail(
        email: email,
        password: password,
        displayName: displayName,
      );
}
