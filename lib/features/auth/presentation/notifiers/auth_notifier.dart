import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upskil_ai/core/error/failures.dart';
import 'package:upskil_ai/features/auth/domain/entities/user_entity.dart';
import 'package:upskil_ai/features/auth/domain/repositories/auth_repository.dart';

// Provided externally (overridden in tests / wired in main.dart)
final authRepositoryProvider = Provider<AuthRepository>(
  (_) => throw UnimplementedError('authRepositoryProvider not wired'),
);

class AuthNotifier extends AsyncNotifier<UserEntity?> {
  @override
  Future<UserEntity?> build() async {
    final repo = ref.watch(authRepositoryProvider);
    // Listen to Firebase auth stream and update state on change
    ref.listen<AuthRepository>(authRepositoryProvider, (_, r) {
      r.authStateChanges.listen((user) => state = AsyncData(user));
    });
    // Emit first event from stream as initial value
    return repo.authStateChanges.first.catchError((_) => null);
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    final repo = ref.read(authRepositoryProvider);
    final (user, failure) =
        await repo.signInWithEmail(email: email, password: password);
    if (failure != null) {
      state = AsyncError(failure, StackTrace.current);
    } else {
      state = AsyncData(user);
    }
  }

  Future<void> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    state = const AsyncLoading();
    final repo = ref.read(authRepositoryProvider);
    final (user, failure) = await repo.signUpWithEmail(
      email: email,
      password: password,
      displayName: displayName,
    );
    if (failure != null) {
      state = AsyncError(failure, StackTrace.current);
    } else {
      state = AsyncData(user);
    }
  }

  Future<void> signInWithGoogle() async {
    state = const AsyncLoading();
    final repo = ref.read(authRepositoryProvider);
    final (user, failure) = await repo.signInWithGoogle();
    if (failure != null) {
      state = AsyncError(failure, StackTrace.current);
    } else {
      state = AsyncData(user);
    }
  }

  Future<void> signInWithApple() async {
    state = const AsyncLoading();
    final repo = ref.read(authRepositoryProvider);
    final (user, failure) = await repo.signInWithApple();
    if (failure != null) {
      state = AsyncError(failure, StackTrace.current);
    } else {
      state = AsyncData(user);
    }
  }

  Future<void> signInWithGitHub() async {
    state = const AsyncLoading();
    final repo = ref.read(authRepositoryProvider);
    final (user, failure) = await repo.signInWithGitHub();
    if (failure != null) {
      state = AsyncError(failure, StackTrace.current);
    } else {
      state = AsyncData(user);
    }
  }

  Future<void> signOut() async {
    final repo = ref.read(authRepositoryProvider);
    await repo.signOut();
    state = const AsyncData(null);
  }

  /// Call this after wizard writes isOnboardingComplete to Firestore,
  /// since Firebase Auth stream does NOT emit on Firestore doc changes.
  Future<void> refreshFromFirestore() async {
    final repo = ref.read(authRepositoryProvider);
    final (user, failure) = await repo.refreshCurrentUser();
    if (failure != null) {
      state = AsyncError(failure, StackTrace.current);
    } else {
      state = AsyncData(user);
    }
  }
}

final authNotifierProvider =
    AsyncNotifierProvider<AuthNotifier, UserEntity?>(AuthNotifier.new);
