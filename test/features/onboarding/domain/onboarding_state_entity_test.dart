import 'package:flutter_test/flutter_test.dart';
import 'package:upskil_ai/features/onboarding/domain/entities/onboarding_state_entity.dart';

void main() {
  const initial = OnboardingStateEntity(
    currentStep: 0,
    selectedCareerTrack: null,
    selectedSkills: [],
    experienceLevel: null,
    learningGoal: null,
  );

  group('OnboardingStateEntity', () {
    test('initial step is 0', () => expect(initial.currentStep, 0));

    test('isComplete false when any field is null', () {
      expect(initial.isComplete, isFalse);
    });

    test('isComplete true when all required fields set', () {
      final complete = initial.copyWith(
        currentStep: 3,
        selectedCareerTrack: 'Mobile Development',
        selectedSkills: ['Flutter'],
        experienceLevel: 'intermediate',
        learningGoal: 'Get a job',
      );
      expect(complete.isComplete, isTrue);
    });

    test('copyWith advances step', () {
      final next = initial.copyWith(currentStep: 1);
      expect(next.currentStep, 1);
      expect(next.selectedCareerTrack, isNull);
    });

    test('equality holds', () {
      const same = OnboardingStateEntity(
        currentStep: 0,
        selectedCareerTrack: null,
        selectedSkills: [],
        experienceLevel: null,
        learningGoal: null,
      );
      expect(initial, same);
    });
  });
}
