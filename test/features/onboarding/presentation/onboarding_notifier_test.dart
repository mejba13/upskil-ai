import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upskil_ai/features/onboarding/domain/entities/onboarding_state_entity.dart';
import 'package:upskil_ai/features/onboarding/presentation/notifiers/onboarding_notifier.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  ProviderContainer makeContainer() => ProviderContainer();

  group('OnboardingNotifier', () {
    test('initial state step is 0', () async {
      final c = makeContainer();
      addTearDown(c.dispose);
      // Give it time to load from prefs
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final state = c.read(onboardingNotifierProvider);
      expect(state.currentStep, 0);
    });

    test('selectCareerTrack updates track', () async {
      final c = makeContainer();
      addTearDown(c.dispose);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      c.read(onboardingNotifierProvider.notifier)
          .selectCareerTrack('Mobile Development');
      expect(
        c.read(onboardingNotifierProvider).selectedCareerTrack,
        'Mobile Development',
      );
    });

    test('toggleSkill adds skill', () async {
      final c = makeContainer();
      addTearDown(c.dispose);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      c.read(onboardingNotifierProvider.notifier).toggleSkill('Flutter');
      expect(
        c.read(onboardingNotifierProvider).selectedSkills,
        contains('Flutter'),
      );
    });

    test('toggleSkill removes skill if already selected', () async {
      final c = makeContainer();
      addTearDown(c.dispose);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final notifier = c.read(onboardingNotifierProvider.notifier);
      notifier.toggleSkill('Flutter');
      notifier.toggleSkill('Flutter');
      expect(
        c.read(onboardingNotifierProvider).selectedSkills,
        isNot(contains('Flutter')),
      );
    });

    test('setExperienceLevel updates level', () async {
      final c = makeContainer();
      addTearDown(c.dispose);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      c.read(onboardingNotifierProvider.notifier)
          .setExperienceLevel('intermediate');
      expect(
        c.read(onboardingNotifierProvider).experienceLevel,
        'intermediate',
      );
    });

    test('setLearningGoal updates goal', () async {
      final c = makeContainer();
      addTearDown(c.dispose);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      c.read(onboardingNotifierProvider.notifier).setLearningGoal('Get a job');
      expect(
        c.read(onboardingNotifierProvider).learningGoal,
        'Get a job',
      );
    });

    test('nextStep advances step', () async {
      final c = makeContainer();
      addTearDown(c.dispose);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      c.read(onboardingNotifierProvider.notifier).nextStep();
      expect(c.read(onboardingNotifierProvider).currentStep, 1);
    });

    test('previousStep retreats step', () async {
      final c = makeContainer();
      addTearDown(c.dispose);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final notifier = c.read(onboardingNotifierProvider.notifier);
      notifier.nextStep();
      notifier.previousStep();
      expect(c.read(onboardingNotifierProvider).currentStep, 0);
    });

    test('previousStep does not go below 0', () async {
      final c = makeContainer();
      addTearDown(c.dispose);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      c.read(onboardingNotifierProvider.notifier).previousStep();
      expect(c.read(onboardingNotifierProvider).currentStep, 0);
    });
  });
}
