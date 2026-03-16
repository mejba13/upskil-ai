import 'package:freezed_annotation/freezed_annotation.dart';

part 'learn_state.freezed.dart';

@freezed
sealed class LearnState with _$LearnState {
  const factory LearnState.loading() = LearnStateLoading;

  const factory LearnState.loaded({
    required String selectedTrack,
    required List<String> skills,
    required Set<String> completedLessonIds,
    required String experienceLevel,
  }) = LearnStateLoaded;

  const factory LearnState.error({required String message}) = LearnStateError;
}
