import 'package:flutter_test/flutter_test.dart';
import 'package:upskil_ai/core/error/failures.dart';

void main() {
  group('Failure subtypes', () {
    test('NetworkFailure holds message', () {
      const f = NetworkFailure('no internet');
      expect(f.message, 'no internet');
    });

    test('AuthFailure holds message', () {
      const f = AuthFailure('wrong-password');
      expect(f.message, 'wrong-password');
    });

    test('ServerFailure holds message', () {
      const f = ServerFailure('500');
      expect(f.message, '500');
    });

    test('CacheFailure holds message', () {
      const f = CacheFailure('read error');
      expect(f.message, 'read error');
    });

    test('UnknownFailure holds message', () {
      const f = UnknownFailure('oops');
      expect(f.message, 'oops');
    });

    test('Failure is sealed — exhaustive switch compiles', () {
      Failure failure = const NetworkFailure('x');
      final msg = switch (failure) {
        NetworkFailure(:final message) => 'net:$message',
        AuthFailure(:final message) => 'auth:$message',
        ServerFailure(:final message) => 'srv:$message',
        CacheFailure(:final message) => 'cache:$message',
        UnknownFailure(:final message) => 'unk:$message',
      };
      expect(msg, 'net:x');
    });
  });
}
