import 'package:flutter_test/flutter_test.dart';
import 'package:upskil_ai/features/auth/data/models/user_model.dart';
import 'package:upskil_ai/features/auth/domain/entities/user_entity.dart';

void main() {
  final now = DateTime(2026, 3, 13);

  final map = <String, dynamic>{
    'uid': 'uid-42',
    'email': 'a@b.com',
    'displayName': 'Alice',
    'photoUrl': null,
    'isEmailVerified': true,
    'isOnboardingComplete': false,
    'selectedCareerTrack': null,
    'selectedSkills': <String>[],
    'experienceLevel': null,
    'learningGoal': null,
    'createdAt': now.toIso8601String(),
  };

  group('UserModel', () {
    test('fromMap deserialises all fields', () {
      final model = UserModel.fromMap(map);
      expect(model.uid, 'uid-42');
      expect(model.email, 'a@b.com');
      expect(model.displayName, 'Alice');
      expect(model.isEmailVerified, isTrue);
      expect(model.isOnboardingComplete, isFalse);
      expect(model.createdAt, now);
    });

    test('toMap round-trips', () {
      final model = UserModel.fromMap(map);
      final out = model.toMap();
      expect(out['uid'], 'uid-42');
      expect(out['email'], 'a@b.com');
      expect(out['createdAt'], now.toIso8601String());
    });

    test('toEntity converts to UserEntity', () {
      final model = UserModel.fromMap(map);
      final entity = model.toEntity();
      expect(entity, isA<UserEntity>());
      expect(entity.uid, model.uid);
      expect(entity.isOnboardingComplete, model.isOnboardingComplete);
    });

    test('fromEntity converts from UserEntity', () {
      const entity = UserEntity(
        uid: 'e1',
        email: 'e@f.com',
        displayName: null,
        photoUrl: null,
        isEmailVerified: false,
        isOnboardingComplete: true,
        selectedCareerTrack: null,
        selectedSkills: [],
        experienceLevel: null,
        learningGoal: null,
        createdAt: null,
      );
      final model = UserModel.fromEntity(entity);
      expect(model.uid, entity.uid);
      expect(model.isOnboardingComplete, entity.isOnboardingComplete);
    });
  });
}
