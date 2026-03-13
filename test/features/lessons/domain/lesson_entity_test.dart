import 'package:flutter_test/flutter_test.dart';
import 'package:upskil_ai/features/lessons/domain/entities/lesson_entity.dart';
import 'package:upskil_ai/features/lessons/domain/entities/quiz_question_entity.dart';

void main() {
  const question = QuizQuestionEntity(
    question: 'Q?',
    options: ['a', 'b', 'c', 'd'],
    answerIndex: 0,
  );

  const lesson = LessonEntity(
    id: 'flutter_0',
    title: 'Intro to Flutter',
    summary: 'Summary text',
    keyConcepts: ['Widgets', 'State'],
    codeExample: 'void main() {}',
    projectTask: 'Build a counter app',
    quiz: [question, question, question, question, question],
    readTimeMin: 5,
  );

  group('LessonEntity', () {
    test('isCompleted defaults to false', () {
      expect(lesson.isCompleted, false);
    });

    test('stores all fields', () {
      expect(lesson.id, 'flutter_0');
      expect(lesson.title, 'Intro to Flutter');
      expect(lesson.quiz.length, 5);
      expect(lesson.readTimeMin, 5);
    });

    test('copyWith isCompleted', () {
      final completed = lesson.copyWith(isCompleted: true);
      expect(completed.isCompleted, true);
      expect(completed.id, lesson.id);
    });

    test('equality works', () {
      const lesson2 = LessonEntity(
        id: 'flutter_0',
        title: 'Intro to Flutter',
        summary: 'Summary text',
        keyConcepts: ['Widgets', 'State'],
        codeExample: 'void main() {}',
        projectTask: 'Build a counter app',
        quiz: [question, question, question, question, question],
        readTimeMin: 5,
      );
      expect(lesson, lesson2);
    });
  });
}
