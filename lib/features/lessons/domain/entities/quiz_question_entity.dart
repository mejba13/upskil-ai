import 'package:freezed_annotation/freezed_annotation.dart';

part 'quiz_question_entity.freezed.dart';

@freezed
class QuizQuestionEntity with _$QuizQuestionEntity {
  const factory QuizQuestionEntity({
    required String question,
    required List<String> options, // always 4 items
    required int answerIndex, // 0-3
  }) = _QuizQuestionEntity;
}
