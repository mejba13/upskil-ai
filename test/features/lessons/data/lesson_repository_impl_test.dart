import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:upskil_ai/core/constants/app_strings.dart';
import 'package:upskil_ai/core/error/failures.dart';
import 'package:upskil_ai/features/lessons/data/datasources/firestore_lesson_cache.dart';
import 'package:upskil_ai/features/lessons/data/datasources/openai_lesson_datasource.dart';
import 'package:upskil_ai/features/lessons/data/models/lesson_model.dart';
import 'package:upskil_ai/features/lessons/data/repositories/lesson_repository_impl.dart';

class MockOpenAIDatasource extends Mock implements OpenAILessonDatasource {}

class MockFirestoreLessonCache extends Mock implements FirestoreLessonCache {}

void main() {
  late MockOpenAIDatasource mockOpenAI;
  late FakeFirebaseFirestore fakeFirestore;
  late FirestoreLessonCache cache;
  late LessonRepositoryImpl repo;

  final quizItem = {
    'question': 'Q?',
    'options': ['a', 'b', 'c', 'd'],
    'answerIndex': 0,
  };

  final lessonJson = {
    'id': 'mobile_development_flutter_0',
    'title': 'Flutter Intro',
    'summary': 'Summary',
    'keyConcepts': ['Widgets'],
    'codeExample': '',
    'projectTask': 'Task',
    'quiz': List.filled(5, quizItem),
    'readTimeMin': 5,
    'isCompleted': false,
  };

  setUpAll(() {
    final fallbackQuiz = List.filled(5, {
      'question': 'Q?',
      'options': ['a', 'b', 'c', 'd'],
      'answerIndex': 0,
    });
    registerFallbackValue(LessonModel.fromJson({
      'id': 'fallback',
      'title': 'Fallback',
      'summary': 'S',
      'keyConcepts': <String>['k'],
      'codeExample': '',
      'projectTask': 'T',
      'quiz': fallbackQuiz,
      'readTimeMin': 1,
      'isCompleted': false,
    }));
  });

  setUp(() {
    mockOpenAI = MockOpenAIDatasource();
    fakeFirestore = FakeFirebaseFirestore();
    cache = FirestoreLessonCache(fakeFirestore);
    repo = LessonRepositoryImpl(
      openaiDatasource: mockOpenAI,
      firestoreCache: cache,
      firestore: fakeFirestore,
    );
  });

  group('LessonRepositoryImpl.getLesson', () {
    test('returns cached lesson without calling OpenAI', () async {
      await fakeFirestore
          .collection('users')
          .doc('u1')
          .collection('lessons')
          .doc('mobile_development_flutter_0')
          .set(lessonJson);

      final (lesson, failure) = await repo.getLesson(
        uid: 'u1',
        track: 'Mobile Development',
        skill: 'Flutter',
        lessonIndex: 0,
        experienceLevel: 'beginner',
      );

      expect(failure, isNull);
      expect(lesson?.title, 'Flutter Intro');
      verifyNever(() => mockOpenAI.generate(
            track: any(named: 'track'),
            skill: any(named: 'skill'),
            lessonIndex: any(named: 'lessonIndex'),
            experienceLevel: any(named: 'experienceLevel'),
          ));
    });

    test('calls OpenAI on cache miss and caches result', () async {
      when(() => mockOpenAI.generate(
            track: any(named: 'track'),
            skill: any(named: 'skill'),
            lessonIndex: any(named: 'lessonIndex'),
            experienceLevel: any(named: 'experienceLevel'),
          )).thenAnswer((_) async => (LessonModel.fromJson(lessonJson), null));

      final (lesson, failure) = await repo.getLesson(
        uid: 'u1',
        track: 'Mobile Development',
        skill: 'Flutter',
        lessonIndex: 0,
        experienceLevel: 'beginner',
      );

      expect(failure, isNull);
      expect(lesson?.title, 'Flutter Intro');

      final cached = await cache.get(
          uid: 'u1', lessonId: 'mobile_development_flutter_0');
      expect(cached, isNotNull);
    });

    test('returns failure when OpenAI fails', () async {
      when(() => mockOpenAI.generate(
            track: any(named: 'track'),
            skill: any(named: 'skill'),
            lessonIndex: any(named: 'lessonIndex'),
            experienceLevel: any(named: 'experienceLevel'),
          )).thenAnswer(
              (_) async => (null, const ServerFailure('generation failed')));

      final (lesson, failure) = await repo.getLesson(
        uid: 'u1',
        track: 'Mobile Development',
        skill: 'Flutter',
        lessonIndex: 0,
        experienceLevel: 'beginner',
      );

      expect(lesson, isNull);
      expect(failure, isA<ServerFailure>());
    });

    test('returns lesson even when firestoreCache.save throws', () async {
      final mockCache = MockFirestoreLessonCache();
      final repoWithMockCache = LessonRepositoryImpl(
        openaiDatasource: mockOpenAI,
        firestoreCache: mockCache,
        firestore: fakeFirestore,
      );

      when(() => mockCache.get(
            uid: any(named: 'uid'),
            lessonId: any(named: 'lessonId'),
          )).thenAnswer((_) async => null);

      when(() => mockOpenAI.generate(
            track: any(named: 'track'),
            skill: any(named: 'skill'),
            lessonIndex: any(named: 'lessonIndex'),
            experienceLevel: any(named: 'experienceLevel'),
          )).thenAnswer((_) async => (LessonModel.fromJson(lessonJson), null));

      when(() => mockCache.save(
            uid: any(named: 'uid'),
            lessonId: any(named: 'lessonId'),
            model: any(named: 'model'),
          )).thenThrow(Exception('Firestore write failed'));

      final (lesson, failure) = await repoWithMockCache.getLesson(
        uid: 'u1',
        track: 'Mobile Development',
        skill: 'Flutter',
        lessonIndex: 0,
        experienceLevel: 'beginner',
      );

      expect(failure, isNull);
      expect(lesson?.title, 'Flutter Intro');
    });

    test('retries once on invalid format then returns failure', () async {
      var callCount = 0;
      when(() => mockOpenAI.generate(
            track: any(named: 'track'),
            skill: any(named: 'skill'),
            lessonIndex: any(named: 'lessonIndex'),
            experienceLevel: any(named: 'experienceLevel'),
          )).thenAnswer((_) async {
        callCount++;
        return (null, const ServerFailure(AppStrings.invalidLessonFormat));
      });

      final (lesson, failure) = await repo.getLesson(
        uid: 'u1',
        track: 'Mobile Development',
        skill: 'Flutter',
        lessonIndex: 0,
        experienceLevel: 'beginner',
      );

      expect(lesson, isNull);
      expect(failure, isA<ServerFailure>());
      expect(callCount, 2);
    });
  });

  group('LessonRepositoryImpl.markLessonComplete', () {
    test('updates Firestore atomically', () async {
      await fakeFirestore.collection('users').doc('u1').set({
        'lessonsCompleted': 0,
        'xp': 0,
        'completedLessonIds': <String>[],
      });

      final failure = await repo.markLessonComplete(
        uid: 'u1',
        lessonId: 'mobile_development_flutter_0',
        xpEarned: 10,
      );

      expect(failure, isNull);
      final doc = await fakeFirestore.collection('users').doc('u1').get();
      expect(doc.data()!['lessonsCompleted'], 1);
      expect(doc.data()!['xp'], 10);
      expect(doc.data()!['completedLessonIds'],
          contains('mobile_development_flutter_0'));
    });
  });
}
