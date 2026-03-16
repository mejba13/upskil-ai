import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:upskil_ai/core/error/failures.dart';
import 'package:upskil_ai/features/auth/domain/entities/user_entity.dart';
import 'package:upskil_ai/features/auth/domain/repositories/auth_repository.dart';

/// In-memory stub for running the app without Firebase.
/// Any email/password is accepted. Users skip onboarding and land
/// directly on the dashboard with pre-seeded demo data.
class StubAuthRepository implements AuthRepository {
  StubAuthRepository({this.firestore});

  final FirebaseFirestore? firestore;
  final _controller = StreamController<UserEntity?>.broadcast();
  UserEntity? _currentUser;

  @override
  Stream<UserEntity?> get authStateChanges async* {
    yield _currentUser;
    yield* _controller.stream;
  }

  @override
  Future<(UserEntity?, Failure?)> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final user = UserEntity(
      uid: 'stub_${email.hashCode}',
      email: email,
      displayName: email.split('@').first,
      isEmailVerified: true,
      isOnboardingComplete: true,
    );
    _currentUser = user;
    await _ensureFirestoreProfile(user);
    _controller.add(user);
    return (user, null);
  }

  @override
  Future<(UserEntity?, Failure?)> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    final user = UserEntity(
      uid: 'stub_${email.hashCode}',
      email: email,
      displayName: displayName ?? email.split('@').first,
      isEmailVerified: true,
      isOnboardingComplete: true,
    );
    _currentUser = user;
    await _ensureFirestoreProfile(user);
    _controller.add(user);
    return (user, null);
  }

  @override
  Future<(UserEntity?, Failure?)> signInWithGoogle() async {
    return signInWithEmail(email: 'demo@google.com', password: 'demo');
  }

  @override
  Future<(UserEntity?, Failure?)> signInWithApple() async {
    return signInWithEmail(email: 'demo@apple.com', password: 'demo');
  }

  @override
  Future<(UserEntity?, Failure?)> signInWithGitHub() async {
    return signInWithEmail(email: 'demo@github.com', password: 'demo');
  }

  @override
  Future<Failure?> signOut() async {
    _currentUser = null;
    _controller.add(null);
    return null;
  }

  @override
  Future<Failure?> sendPasswordResetEmail(String email) async {
    return null;
  }

  @override
  Future<(UserEntity?, Failure?)> refreshCurrentUser() async {
    if (_currentUser == null) return (null, null);
    _currentUser = _currentUser!.copyWith(isOnboardingComplete: true);
    _controller.add(_currentUser);
    return (_currentUser, null);
  }

  /// Ensures a Firestore profile document exists for this user
  /// so Home/Learn/Profile screens have data to display.
  Future<void> _ensureFirestoreProfile(UserEntity user) async {
    if (firestore == null) return;
    final doc = firestore!.collection('users').doc(user.uid);
    final snapshot = await doc.get();
    if (!snapshot.exists) {
      await doc.set({
        'displayName': user.displayName ?? 'Learner',
        'email': user.email,
        'isOnboardingComplete': true,
        'track': 'Mobile Development',
        'selectedCareerTrack': 'Mobile Development',
        'selectedSkills': ['Flutter', 'React Native', 'iOS (Swift)'],
        'experienceLevel': 'intermediate',
        'learningGoal': 'promotion',
        'xp': 420,
        'streakDays': 3,
        'completedLessons': ['mobile_development_flutter_0'],
        'completedLessonIds': ['mobile_development_flutter_0'],
      });
    }
  }
}
