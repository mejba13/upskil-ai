import 'package:flutter_test/flutter_test.dart';
import 'package:upskil_ai/features/auth/domain/entities/user_entity.dart';

void main() {
  const user = UserEntity(
    uid: 'uid-1',
    email: 'test@upskil.ai',
    displayName: 'Test User',
    photoUrl: null,
    isEmailVerified: true,
    isOnboardingComplete: false,
    selectedCareerTrack: null,
    selectedSkills: [],
    experienceLevel: null,
    learningGoal: null,
    createdAt: null,
  );

  group('UserEntity', () {
    test('holds uid and email', () {
      expect(user.uid, 'uid-1');
      expect(user.email, 'test@upskil.ai');
    });

    test('copyWith updates single field', () {
      final updated = user.copyWith(isOnboardingComplete: true);
      expect(updated.isOnboardingComplete, isTrue);
      expect(updated.uid, user.uid);
    });

    test('equality holds for identical values', () {
      const same = UserEntity(
        uid: 'uid-1',
        email: 'test@upskil.ai',
        displayName: 'Test User',
        photoUrl: null,
        isEmailVerified: true,
        isOnboardingComplete: false,
        selectedCareerTrack: null,
        selectedSkills: [],
        experienceLevel: null,
        learningGoal: null,
        createdAt: null,
      );
      expect(user, same);
    });

    test('isNewUser true when onboarding incomplete', () {
      expect(user.isNewUser, isTrue);
    });

    test('isNewUser false when onboarding complete', () {
      expect(user.copyWith(isOnboardingComplete: true).isNewUser, isFalse);
    });
  });
}
