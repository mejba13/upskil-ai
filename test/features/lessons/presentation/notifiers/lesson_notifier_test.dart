import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:upskil_ai/core/error/failures.dart';
import 'package:upskil_ai/features/lessons/domain/entities/quiz_question_entity.dart';
import 'package:upskil_ai/features/lessons/domain/repositories/lesson_repository.dart';
import 'package:upskil_ai/features/lessons/presentation/notifiers/lesson_notifier.dart';

class MockLessonRepository extends Mock implements LessonRepository {}

final _quiz = [
  const QuizQuestionEntity(
    question: 'Q1',
    options: ['A', 'B', 'C', 'D'],
    answerIndex: 0,
  ),
  const QuizQuestionEntity(
    question: 'Q2',
    options: ['A', 'B', 'C', 'D'],
    answerIndex: 1,
  ),
  const QuizQuestionEntity(
    question: 'Q3',
    options: ['A', 'B', 'C', 'D'],
    answerIndex: 2,
  ),
  const QuizQuestionEntity(
    question: 'Q4',
    options: ['A', 'B', 'C', 'D'],
    answerIndex: 3,
  ),
  const QuizQuestionEntity(
    question: 'Q5',
    options: ['A', 'B', 'C', 'D'],
    answerIndex: 0,
  ),
];

final _lesson = LessonEntity(
  id: 'test_lesson_0',
  title: 'Test Lesson',
  summary: 'A summary',
  keyConcepts: ['concept1'],
  codeExample: '',
  projectTask: 'Do something',
  quiz: _quiz,
  readTimeMin: 5,
);

void main() {
  late MockLessonRepository repo;

  setUp(() {
    repo = MockLessonRepository();
  });

  ProviderContainer makeContainer() => ProviderContainer(
        overrides: [
          lessonRepositoryProvider.overrideWithValue(repo),
        ],
      );

  group('LessonNotifier', () {
    test('build() returns LessonState.initial()', () {
      final container = makeContainer();
      addTearDown(container.dispose);
      final state = container.read(lessonNotifierProvider('test_lesson_0'));
      expect(state, const LessonState.initial());
    });

    test('loadLesson transitions loading → loaded on success', () async {
      when(() => repo.getLesson(
            uid: any(named: 'uid'),
            track: any(named: 'track'),
            skill: any(named: 'skill'),
            lessonIndex: any(named: 'lessonIndex'),
            experienceLevel: any(named: 'experienceLevel'),
          )).thenAnswer((_) async => (_lesson, null));

      final container = makeContainer();
      addTearDown(container.dispose);
      final notifier =
          container.read(lessonNotifierProvider('test_lesson_0').notifier);

      await notifier.loadLesson(
        uid: 'uid1',
        track: 'Mobile Development',
        skill: 'Flutter',
        index: 0,
        experienceLevel: 'beginner',
      );

      final state = container.read(lessonNotifierProvider('test_lesson_0'));
      expect(state, LessonState.loaded(lesson: _lesson));
    });

    test('loadLesson transitions to error on failure', () async {
      when(() => repo.getLesson(
            uid: any(named: 'uid'),
            track: any(named: 'track'),
            skill: any(named: 'skill'),
            lessonIndex: any(named: 'lessonIndex'),
            experienceLevel: any(named: 'experienceLevel'),
          )).thenAnswer(
              (_) async => (null, const ServerFailure('Something went wrong')));

      final container = makeContainer();
      addTearDown(container.dispose);
      final notifier =
          container.read(lessonNotifierProvider('test_lesson_0').notifier);

      await notifier.loadLesson(
        uid: 'uid1',
        track: 'Mobile Development',
        skill: 'Flutter',
        index: 0,
        experienceLevel: 'beginner',
      );

      final state = container.read(lessonNotifierProvider('test_lesson_0'));
      expect(
          state, const LessonState.error(message: 'Something went wrong'));
    });

    test('startQuiz from loaded state transitions to quizActive with all-null answers',
        () async {
      when(() => repo.getLesson(
            uid: any(named: 'uid'),
            track: any(named: 'track'),
            skill: any(named: 'skill'),
            lessonIndex: any(named: 'lessonIndex'),
            experienceLevel: any(named: 'experienceLevel'),
          )).thenAnswer((_) async => (_lesson, null));

      final container = makeContainer();
      addTearDown(container.dispose);
      final notifier =
          container.read(lessonNotifierProvider('test_lesson_0').notifier);

      await notifier.loadLesson(
        uid: 'uid1',
        track: 'Mobile Development',
        skill: 'Flutter',
        index: 0,
        experienceLevel: 'beginner',
      );
      notifier.startQuiz();

      final state = container.read(lessonNotifierProvider('test_lesson_0'));
      bool wasQuizActive = false;
      state.mapOrNull(
        quizActive: (s) {
          wasQuizActive = true;
          expect(s.questionIndex, 0);
          expect(s.selectedAnswer, isNull);
          expect(s.showFeedback, isFalse);
          expect(s.answers, List.filled(5, null));
        },
      );
      expect(wasQuizActive, isTrue, reason: 'Expected quizActive state');
    });

    test('selectAnswer sets showFeedback=true and records the answer', () async {
      when(() => repo.getLesson(
            uid: any(named: 'uid'),
            track: any(named: 'track'),
            skill: any(named: 'skill'),
            lessonIndex: any(named: 'lessonIndex'),
            experienceLevel: any(named: 'experienceLevel'),
          )).thenAnswer((_) async => (_lesson, null));

      final container = makeContainer();
      addTearDown(container.dispose);
      final notifier =
          container.read(lessonNotifierProvider('test_lesson_0').notifier);

      await notifier.loadLesson(
        uid: 'uid1',
        track: 'Mobile Development',
        skill: 'Flutter',
        index: 0,
        experienceLevel: 'beginner',
      );
      notifier.startQuiz();
      notifier.selectAnswer(2);

      final state = container.read(lessonNotifierProvider('test_lesson_0'));
      state.mapOrNull(
        quizActive: (s) {
          expect(s.selectedAnswer, 2);
          expect(s.showFeedback, isTrue);
          expect(s.answers[0], 2);
        },
      );
    });

    test('nextQuestion advances questionIndex and clears selectedAnswer/showFeedback',
        () async {
      when(() => repo.getLesson(
            uid: any(named: 'uid'),
            track: any(named: 'track'),
            skill: any(named: 'skill'),
            lessonIndex: any(named: 'lessonIndex'),
            experienceLevel: any(named: 'experienceLevel'),
          )).thenAnswer((_) async => (_lesson, null));

      final container = makeContainer();
      addTearDown(container.dispose);
      final notifier =
          container.read(lessonNotifierProvider('test_lesson_0').notifier);

      await notifier.loadLesson(
        uid: 'uid1',
        track: 'Mobile Development',
        skill: 'Flutter',
        index: 0,
        experienceLevel: 'beginner',
      );
      notifier.startQuiz();
      notifier.selectAnswer(0);
      await notifier.nextQuestion();

      final state = container.read(lessonNotifierProvider('test_lesson_0'));
      state.mapOrNull(
        quizActive: (s) {
          expect(s.questionIndex, 1);
          expect(s.selectedAnswer, isNull);
          expect(s.showFeedback, isFalse);
        },
      );
    });

    test('nextQuestion on last question transitions to quizComplete with correct score',
        () async {
      when(() => repo.getLesson(
            uid: any(named: 'uid'),
            track: any(named: 'track'),
            skill: any(named: 'skill'),
            lessonIndex: any(named: 'lessonIndex'),
            experienceLevel: any(named: 'experienceLevel'),
          )).thenAnswer((_) async => (_lesson, null));

      final container = makeContainer();
      addTearDown(container.dispose);
      final notifier =
          container.read(lessonNotifierProvider('test_lesson_0').notifier);

      await notifier.loadLesson(
        uid: 'uid1',
        track: 'Mobile Development',
        skill: 'Flutter',
        index: 0,
        experienceLevel: 'beginner',
      );
      notifier.startQuiz();

      // Answer all 5 questions: correct answers are [0, 1, 2, 3, 0]
      // We answer [0, 1, 2, 3, 1] → 4 correct
      final answers = [0, 1, 2, 3, 1];
      for (int i = 0; i < _quiz.length; i++) {
        notifier.selectAnswer(answers[i]);
        await notifier.nextQuestion();
      }

      final state = container.read(lessonNotifierProvider('test_lesson_0'));
      bool wasQuizComplete = false;
      state.mapOrNull(
        quizComplete: (s) {
          wasQuizComplete = true;
          expect(s.score, 4); // 4 correct out of 5
          expect(s.lesson, _lesson);
        },
      );
      expect(wasQuizComplete, isTrue, reason: 'Expected quizComplete state');
    });

    test('completeLesson succeeds and updates lesson to isCompleted=true',
        () async {
      when(() => repo.getLesson(
            uid: any(named: 'uid'),
            track: any(named: 'track'),
            skill: any(named: 'skill'),
            lessonIndex: any(named: 'lessonIndex'),
            experienceLevel: any(named: 'experienceLevel'),
          )).thenAnswer((_) async => (_lesson, null));

      when(() => repo.markLessonComplete(
            uid: any(named: 'uid'),
            lessonId: any(named: 'lessonId'),
            xpEarned: any(named: 'xpEarned'),
          )).thenAnswer((_) async => null);

      final container = makeContainer();
      addTearDown(container.dispose);
      final notifier =
          container.read(lessonNotifierProvider('test_lesson_0').notifier);

      await notifier.loadLesson(
        uid: 'uid1',
        track: 'Mobile Development',
        skill: 'Flutter',
        index: 0,
        experienceLevel: 'beginner',
      );
      notifier.startQuiz();

      // Answer all 5 questions and finish the quiz
      final answers = [0, 1, 2, 3, 0]; // all correct
      for (int i = 0; i < _quiz.length; i++) {
        notifier.selectAnswer(answers[i]);
        await notifier.nextQuestion();
      }

      await notifier.completeLesson(uid: 'uid1', xpEarned: 10);

      final state = container.read(lessonNotifierProvider('test_lesson_0'));
      bool wasQuizComplete = false;
      state.mapOrNull(
        quizComplete: (s) {
          wasQuizComplete = true;
          expect(s.lesson.isCompleted, isTrue);
          expect(s.score, 5);
        },
      );
      expect(wasQuizComplete, isTrue, reason: 'Expected quizComplete state after completeLesson');
    });

    test('completeLesson on repo failure transitions to error state', () async {
      when(() => repo.getLesson(
            uid: any(named: 'uid'),
            track: any(named: 'track'),
            skill: any(named: 'skill'),
            lessonIndex: any(named: 'lessonIndex'),
            experienceLevel: any(named: 'experienceLevel'),
          )).thenAnswer((_) async => (_lesson, null));

      when(() => repo.markLessonComplete(
            uid: any(named: 'uid'),
            lessonId: any(named: 'lessonId'),
            xpEarned: any(named: 'xpEarned'),
          )).thenAnswer((_) async => const ServerFailure('Failed to save progress'));

      final container = makeContainer();
      addTearDown(container.dispose);
      final notifier =
          container.read(lessonNotifierProvider('test_lesson_0').notifier);

      await notifier.loadLesson(
        uid: 'uid1',
        track: 'Mobile Development',
        skill: 'Flutter',
        index: 0,
        experienceLevel: 'beginner',
      );
      notifier.startQuiz();

      // Answer all 5 questions and finish the quiz
      final answers = [0, 1, 2, 3, 0]; // all correct
      for (int i = 0; i < _quiz.length; i++) {
        notifier.selectAnswer(answers[i]);
        await notifier.nextQuestion();
      }

      await notifier.completeLesson(uid: 'uid1', xpEarned: 10);

      final state = container.read(lessonNotifierProvider('test_lesson_0'));
      expect(state, const LessonState.error(message: 'Failed to save progress'));
    });
  });
}
