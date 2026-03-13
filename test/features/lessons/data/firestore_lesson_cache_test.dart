import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upskil_ai/features/lessons/data/datasources/firestore_lesson_cache.dart';
import 'package:upskil_ai/features/lessons/data/models/lesson_model.dart';

void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late FirestoreLessonCache cache;

  final quizItem = {
    'question': 'Q?',
    'options': ['a', 'b', 'c', 'd'],
    'answerIndex': 0,
  };

  final lessonData = {
    'id': 'track_skill_0',
    'title': 'Test Lesson',
    'summary': 'Summary',
    'keyConcepts': ['A'],
    'codeExample': '',
    'projectTask': 'Do it',
    'quiz': List.filled(5, quizItem),
    'readTimeMin': 3,
    'isCompleted': false,
  };

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    cache = FirestoreLessonCache(fakeFirestore);
  });

  group('FirestoreLessonCache', () {
    test('get returns null on cache miss', () async {
      final result = await cache.get(uid: 'u1', lessonId: 'missing');
      expect(result, isNull);
    });

    test('save writes to correct Firestore path', () async {
      final model = LessonModel.fromJson(lessonData);
      await cache.save(uid: 'u1', lessonId: 'track_skill_0', model: model);

      final doc = await fakeFirestore
          .collection('users')
          .doc('u1')
          .collection('lessons')
          .doc('track_skill_0')
          .get();
      expect(doc.exists, true);
      expect(doc.data()!['title'], 'Test Lesson');
    });

    test('get returns model after save', () async {
      final model = LessonModel.fromJson(lessonData);
      await cache.save(uid: 'u1', lessonId: 'track_skill_0', model: model);

      final result = await cache.get(uid: 'u1', lessonId: 'track_skill_0');
      expect(result, isNotNull);
      expect(result!.id, 'track_skill_0');
    });
  });
}
