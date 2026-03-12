import 'package:freezed_annotation/freezed_annotation.dart';

part 'onboarding_state_entity.freezed.dart';

@freezed
class OnboardingStateEntity with _$OnboardingStateEntity {
  const OnboardingStateEntity._();

  const factory OnboardingStateEntity({
    required int currentStep,
    String? selectedCareerTrack,
    @Default([]) List<String> selectedSkills,
    String? experienceLevel,
    String? learningGoal,
  }) = _OnboardingStateEntity;

  bool get isComplete =>
      selectedCareerTrack != null &&
      selectedSkills.isNotEmpty &&
      experienceLevel != null &&
      learningGoal != null;
}
