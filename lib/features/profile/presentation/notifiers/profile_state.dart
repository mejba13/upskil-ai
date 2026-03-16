import 'package:freezed_annotation/freezed_annotation.dart';

part 'profile_state.freezed.dart';

@freezed
sealed class ProfileState with _$ProfileState {
  const factory ProfileState.loading() = ProfileStateLoading;

  const factory ProfileState.loaded({
    required String displayName,
    required String email,
    required int xp,
    required int streakDays,
    required int completedLessons,
    required String experienceLevel,
    required bool notificationsEnabled,
  }) = ProfileStateLoaded;

  const factory ProfileState.saving() = ProfileStateSaving;

  const factory ProfileState.error({required String message}) =
      ProfileStateError;
}
