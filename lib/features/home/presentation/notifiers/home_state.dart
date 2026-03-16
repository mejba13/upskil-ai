import 'package:freezed_annotation/freezed_annotation.dart';

part 'home_state.freezed.dart';

@freezed
sealed class HomeState with _$HomeState {
  const factory HomeState.loading() = _Loading;
  const factory HomeState.loaded({
    required String displayName,
    required int xp,
    required int streakDays,
    required int completedLessons,
    required String dailyLessonId,
    required String dailyTrack,
    required String dailySkill,
    required int dailyIndex,
    required String experienceLevel,
  }) = _Loaded;
  const factory HomeState.error({required String message}) = _Error;
}
