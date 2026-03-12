import 'package:upskil_ai/core/error/failures.dart';
import 'package:upskil_ai/features/auth/domain/repositories/auth_repository.dart';

class SignOut {
  const SignOut(this._repository);
  final AuthRepository _repository;

  Future<Failure?> call() => _repository.signOut();
}
