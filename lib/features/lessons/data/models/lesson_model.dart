import 'package:upskil_ai/features/lessons/domain/entities/lesson_entity.dart';
import 'package:upskil_ai/features/lessons/domain/entities/quiz_question_entity.dart';

class QuizQuestionModel {
  const QuizQuestionModel({
    required this.question,
    required this.options,
    required this.answerIndex,
  });

  final String question;
  final List<String> options;
  final int answerIndex;

  factory QuizQuestionModel.fromJson(Map<String, dynamic> json) =>
      QuizQuestionModel(
        question: json['question'] as String,
        options: List<String>.from(json['options'] as List),
        answerIndex: json['answerIndex'] as int,
      );

  Map<String, dynamic> toJson() => {
        'question': question,
        'options': options,
        'answerIndex': answerIndex,
      };

  QuizQuestionEntity toEntity() => QuizQuestionEntity(
        question: question,
        options: options,
        answerIndex: answerIndex,
      );
}

class LessonModel {
  const LessonModel({
    required this.id,
    required this.title,
    required this.summary,
    required this.keyConcepts,
    required this.codeExample,
    required this.projectTask,
    required this.quiz,
    required this.readTimeMin,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final String summary;
  final List<String> keyConcepts;
  final String codeExample;
  final String projectTask;
  final List<QuizQuestionModel> quiz;
  final int readTimeMin;
  final bool isCompleted;

  factory LessonModel.fromJson(Map<String, dynamic> json) {
    final quizList = (json['quiz'] as List)
        .map((q) => QuizQuestionModel.fromJson(q as Map<String, dynamic>))
        .toList();
    if (quizList.length != 5) {
      throw FormatException(
          'quiz must have exactly 5 questions, got ${quizList.length}');
    }
    return LessonModel(
      id: json['id'] as String,
      title: json['title'] as String,
      summary: json['summary'] as String,
      keyConcepts: List<String>.from(json['keyConcepts'] as List),
      codeExample: json['codeExample'] as String? ?? '',
      projectTask: json['projectTask'] as String,
      quiz: quizList,
      readTimeMin: json['readTimeMin'] as int,
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'summary': summary,
        'keyConcepts': keyConcepts,
        'codeExample': codeExample,
        'projectTask': projectTask,
        'quiz': quiz.map((q) => q.toJson()).toList(),
        'readTimeMin': readTimeMin,
        'isCompleted': isCompleted,
      };

  LessonEntity toEntity() => LessonEntity(
        id: id,
        title: title,
        summary: summary,
        keyConcepts: keyConcepts,
        codeExample: codeExample,
        projectTask: projectTask,
        quiz: quiz.map((q) => q.toEntity()).toList(),
        readTimeMin: readTimeMin,
        isCompleted: isCompleted,
      );

  LessonModel copyWith({bool? isCompleted}) => LessonModel(
        id: id,
        title: title,
        summary: summary,
        keyConcepts: keyConcepts,
        codeExample: codeExample,
        projectTask: projectTask,
        quiz: quiz,
        readTimeMin: readTimeMin,
        isCompleted: isCompleted ?? this.isCompleted,
      );
}
