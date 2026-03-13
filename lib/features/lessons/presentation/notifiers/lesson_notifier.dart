import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upskil_ai/features/lessons/domain/repositories/lesson_repository.dart';
import 'lesson_state.dart';

export 'lesson_state.dart';

/// Family provider — keyed by [lessonId].
/// Usage: `ref.watch(lessonNotifierProvider('lesson-id'))`
final lessonNotifierProvider =
    NotifierProviderFamily<LessonNotifier, LessonState, String>(
  LessonNotifier.new,
);

class LessonNotifier extends FamilyNotifier<LessonState, String> {
  @override
  LessonState build(String arg) => const LessonState.initial();

  /// The lessonId passed as the family argument.
  String get lessonId => arg;

  Future<void> loadLesson({
    required String uid,
    required String track,
    required String skill,
    required int index,
    required String experienceLevel,
  }) async {
    state = const LessonState.loading();
    final repo = ref.read(lessonRepositoryProvider);
    final (lesson, failure) = await repo.getLesson(
      uid: uid,
      track: track,
      skill: skill,
      lessonIndex: index,
      experienceLevel: experienceLevel,
    );
    if (failure != null) {
      state = LessonState.error(message: failure.message);
    } else {
      state = LessonState.loaded(lesson: lesson!);
    }
  }

  void startQuiz() {
    state.mapOrNull(
      loaded: (s) {
        state = LessonState.quizActive(
          lesson: s.lesson,
          questionIndex: 0,
          selectedAnswer: null,
          showFeedback: false,
          answers: List.filled(s.lesson.quiz.length, null),
        );
      },
    );
  }

  void selectAnswer(int answerIndex) {
    state.mapOrNull(
      quizActive: (s) {
        if (s.showFeedback) return; // ignore taps during feedback
        final updatedAnswers = List<int?>.from(s.answers)
          ..[s.questionIndex] = answerIndex;
        state = s.copyWith(
          selectedAnswer: answerIndex,
          showFeedback: true,
          answers: updatedAnswers,
        );
      },
    );
  }

  Future<void> nextQuestion() async {
    state.mapOrNull(
      quizActive: (s) {
        final nextIndex = s.questionIndex + 1;
        if (nextIndex >= s.lesson.quiz.length) {
          // Calculate score based on recorded answers
          int score = 0;
          for (int i = 0; i < s.lesson.quiz.length; i++) {
            if (s.answers[i] == s.lesson.quiz[i].answerIndex) score++;
          }
          state = LessonState.quizComplete(lesson: s.lesson, score: score);
        } else {
          state = s.copyWith(
            questionIndex: nextIndex,
            selectedAnswer: null,
            showFeedback: false,
          );
        }
      },
    );
  }

  Future<void> completeLesson({
    required String uid,
    required int xpEarned,
  }) async {
    // Extract quiz-complete data; return early if not in that state.
    LessonEntity? completedLesson;
    int? completedScore;
    state.mapOrNull(
      quizComplete: (s) {
        completedLesson = s.lesson;
        completedScore = s.score;
      },
    );
    if (completedLesson == null || completedScore == null) return;

    final repo = ref.read(lessonRepositoryProvider);
    final failure = await repo.markLessonComplete(
      uid: uid,
      lessonId: completedLesson!.id,
      xpEarned: xpEarned,
    );

    if (failure != null) {
      state = LessonState.error(message: failure.message);
    } else {
      state = LessonState.quizComplete(
        lesson: completedLesson!.copyWith(isCompleted: true),
        score: completedScore!,
      );
    }
  }
}
