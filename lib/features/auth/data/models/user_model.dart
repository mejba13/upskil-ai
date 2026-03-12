import 'package:upskil_ai/features/auth/domain/entities/user_entity.dart';

class UserModel {
  const UserModel({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
    required this.isEmailVerified,
    required this.isOnboardingComplete,
    this.selectedCareerTrack,
    this.selectedSkills = const [],
    this.experienceLevel,
    this.learningGoal,
    this.createdAt,
  });

  final String uid;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final bool isEmailVerified;
  final bool isOnboardingComplete;
  final String? selectedCareerTrack;
  final List<String> selectedSkills;
  final String? experienceLevel;
  final String? learningGoal;
  final DateTime? createdAt;

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
        uid: map['uid'] as String,
        email: map['email'] as String,
        displayName: map['displayName'] as String?,
        photoUrl: map['photoUrl'] as String?,
        isEmailVerified: (map['isEmailVerified'] as bool?) ?? false,
        isOnboardingComplete: (map['isOnboardingComplete'] as bool?) ?? false,
        selectedCareerTrack: map['selectedCareerTrack'] as String?,
        selectedSkills: (map['selectedSkills'] as List?)
                ?.cast<String>() ??
            [],
        experienceLevel: map['experienceLevel'] as String?,
        learningGoal: map['learningGoal'] as String?,
        createdAt: map['createdAt'] != null
            ? DateTime.parse(map['createdAt'] as String)
            : null,
      );

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'email': email,
        'displayName': displayName,
        'photoUrl': photoUrl,
        'isEmailVerified': isEmailVerified,
        'isOnboardingComplete': isOnboardingComplete,
        'selectedCareerTrack': selectedCareerTrack,
        'selectedSkills': selectedSkills,
        'experienceLevel': experienceLevel,
        'learningGoal': learningGoal,
        'createdAt': createdAt?.toIso8601String(),
      };

  factory UserModel.fromEntity(UserEntity entity) => UserModel(
        uid: entity.uid,
        email: entity.email,
        displayName: entity.displayName,
        photoUrl: entity.photoUrl,
        isEmailVerified: entity.isEmailVerified,
        isOnboardingComplete: entity.isOnboardingComplete,
        selectedCareerTrack: entity.selectedCareerTrack,
        selectedSkills: entity.selectedSkills,
        experienceLevel: entity.experienceLevel,
        learningGoal: entity.learningGoal,
        createdAt: entity.createdAt,
      );

  UserEntity toEntity() => UserEntity(
        uid: uid,
        email: email,
        displayName: displayName,
        photoUrl: photoUrl,
        isEmailVerified: isEmailVerified,
        isOnboardingComplete: isOnboardingComplete,
        selectedCareerTrack: selectedCareerTrack,
        selectedSkills: selectedSkills,
        experienceLevel: experienceLevel,
        learningGoal: learningGoal,
        createdAt: createdAt,
      );
}
