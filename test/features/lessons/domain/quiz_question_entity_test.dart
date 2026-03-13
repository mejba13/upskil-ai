import 'package:flutter_test/flutter_test.dart';
import 'package:upskil_ai/features/lessons/domain/entities/quiz_question_entity.dart';

void main() {
  group('QuizQuestionEntity', () {
    const q = QuizQuestionEntity(
      question: 'What is Flutter?',
      options: ['A framework', 'A language', 'A database', 'An OS'],
      answerIndex: 0,
    );

    test('stores question', () => expect(q.question, 'What is Flutter?'));
    test('stores 4 options', () => expect(q.options.length, 4));
    test('stores answerIndex', () => expect(q.answerIndex, 0));
    test('equality works', () {
      const q2 = QuizQuestionEntity(
        question: 'What is Flutter?',
        options: ['A framework', 'A language', 'A database', 'An OS'],
        answerIndex: 0,
      );
      expect(q, q2);
    });
  });
}
