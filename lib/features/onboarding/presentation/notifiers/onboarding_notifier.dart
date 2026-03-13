import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upskil_ai/features/onboarding/domain/entities/onboarding_state_entity.dart';

const _kOnboardingKey = 'onboarding_state';

class OnboardingNotifier extends Notifier<OnboardingStateEntity> {
  @override
  OnboardingStateEntity build() {
    _loadFromPrefs();
    return const OnboardingStateEntity(currentStep: 0);
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_kOnboardingKey);
    if (json != null) {
      try {
        final map = jsonDecode(json) as Map<String, dynamic>;
        state = OnboardingStateEntity(
          currentStep: (map['currentStep'] as num?)?.toInt() ?? 0,
          selectedCareerTrack: map['selectedCareerTrack'] as String?,
          selectedSkills: (map['selectedSkills'] as List?)?.cast<String>() ?? [],
          experienceLevel: map['experienceLevel'] as String?,
          learningGoal: map['learningGoal'] as String?,
        );
      } catch (_) {
        // Corrupt data — start fresh
      }
    }
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kOnboardingKey,
      jsonEncode({
        'currentStep': state.currentStep,
        'selectedCareerTrack': state.selectedCareerTrack,
        'selectedSkills': state.selectedSkills,
        'experienceLevel': state.experienceLevel,
        'learningGoal': state.learningGoal,
      }),
    );
  }

  void selectCareerTrack(String track) {
    state = state.copyWith(selectedCareerTrack: track, selectedSkills: []);
    _persist();
  }

  void toggleSkill(String skill) {
    final skills = List<String>.from(state.selectedSkills);
    if (skills.contains(skill)) {
      skills.remove(skill);
    } else {
      skills.add(skill);
    }
    state = state.copyWith(selectedSkills: skills);
    _persist();
  }

  void setExperienceLevel(String level) {
    state = state.copyWith(experienceLevel: level);
    _persist();
  }

  void setLearningGoal(String goal) {
    state = state.copyWith(learningGoal: goal);
    _persist();
  }

  void nextStep() {
    state = state.copyWith(currentStep: state.currentStep + 1);
    _persist();
  }

  void previousStep() {
    if (state.currentStep > 0) {
      state = state.copyWith(currentStep: state.currentStep - 1);
      _persist();
    }
  }

  Future<void> clearSavedProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kOnboardingKey);
    state = const OnboardingStateEntity(currentStep: 0);
  }
}

final onboardingNotifierProvider =
    NotifierProvider<OnboardingNotifier, OnboardingStateEntity>(
  OnboardingNotifier.new,
);
