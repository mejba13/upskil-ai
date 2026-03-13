import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:upskil_ai/features/lessons/domain/entities/quiz_question_entity.dart';

part 'lesson_entity.freezed.dart';

@freezed
class LessonEntity with _$LessonEntity {
  const factory LessonEntity({
    required String id,
    required String title,
    required String summary,
    required List<String> keyConcepts,
    required String codeExample,
    required String projectTask,
    required List<QuizQuestionEntity> quiz,
    required int readTimeMin,
    @Default(false) bool isCompleted,
  }) = _LessonEntity;
}
