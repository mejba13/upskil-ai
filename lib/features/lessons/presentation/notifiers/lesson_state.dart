import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:upskil_ai/features/lessons/domain/entities/lesson_entity.dart';

part 'lesson_state.freezed.dart';

@freezed
sealed class LessonState with _$LessonState {
  const factory LessonState.initial() = _Initial;
  const factory LessonState.loading() = _Loading;
  const factory LessonState.loaded({required LessonEntity lesson}) = _Loaded;
  const factory LessonState.quizActive({
    required LessonEntity lesson,
    required int questionIndex,
    int? selectedAnswer,
    required bool showFeedback,
    required List<int?> answers,
  }) = _QuizActive;
  const factory LessonState.quizComplete({
    required LessonEntity lesson,
    required int score,
  }) = _QuizComplete;
  const factory LessonState.error({required String message}) = _Error;
}
