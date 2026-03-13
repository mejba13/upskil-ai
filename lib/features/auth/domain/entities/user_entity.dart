import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_entity.freezed.dart';

@freezed
class UserEntity with _$UserEntity {
  const UserEntity._();

  const factory UserEntity({
    required String uid,
    required String email,
    String? displayName,
    String? photoUrl,
    required bool isEmailVerified,
    required bool isOnboardingComplete,
    String? selectedCareerTrack,
    @Default([]) List<String> selectedSkills,
    String? experienceLevel,
    String? learningGoal,
    DateTime? createdAt,
  }) = _UserEntity;

  bool get isNewUser => !isOnboardingComplete;
}
