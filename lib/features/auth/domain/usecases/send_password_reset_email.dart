import 'package:upskil_ai/core/error/failures.dart';
import 'package:upskil_ai/features/auth/domain/repositories/auth_repository.dart';

class SendPasswordResetEmail {
  const SendPasswordResetEmail(this._repository);
  final AuthRepository _repository;

  Future<Failure?> call(String email) =>
      _repository.sendPasswordResetEmail(email);
}
