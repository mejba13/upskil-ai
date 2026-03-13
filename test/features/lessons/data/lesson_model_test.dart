import 'package:flutter_test/flutter_test.dart';
import 'package:upskil_ai/features/lessons/data/models/lesson_model.dart';
import 'package:upskil_ai/features/lessons/domain/entities/lesson_entity.dart';

void main() {
  final quizItem = {
    'question': 'Q?',
    'options': ['a', 'b', 'c', 'd'],
    'answerIndex': 0,
  };

  final validJson = {
    'id': 'flutter_0',
    'title': 'Intro',
    'summary': 'summary text',
    'keyConcepts': ['a', 'b'],
    'codeExample': 'void main() {}',
    'projectTask': 'Build something',
    'quiz': List.generate(5, (_) => quizItem),
    'readTimeMin': 5,
    'isCompleted': false,
  };

  group('LessonModel', () {
    test('fromJson parses correctly', () {
      final model = LessonModel.fromJson(validJson);
      expect(model.id, 'flutter_0');
      expect(model.quiz.length, 5);
      expect(model.readTimeMin, 5);
    });

    test('toJson round-trips', () {
      final model = LessonModel.fromJson(validJson);
      final json = model.toJson();
      expect(json['id'], 'flutter_0');
      expect(json['quiz'], hasLength(5));
    });

    test('toEntity returns LessonEntity', () {
      final entity = LessonModel.fromJson(validJson).toEntity();
      expect(entity, isA<LessonEntity>());
      expect(entity.id, 'flutter_0');
    });

    test('fromJson throws FormatException if quiz.length != 5', () {
      final badJson = Map<String, dynamic>.from(validJson);
      badJson['quiz'] = [quizItem]; // only 1 item
      expect(() => LessonModel.fromJson(badJson), throwsA(isA<FormatException>()));
    });
  });
}
