import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upskil_ai/core/constants/app_durations.dart';
import 'package:upskil_ai/features/lessons/domain/entities/lesson_entity.dart';
import 'package:upskil_ai/features/lessons/domain/entities/quiz_question_entity.dart';
import 'package:upskil_ai/features/lessons/presentation/notifiers/lesson_notifier.dart';

/// Inline quiz widget — rendered by [LessonScreen] when state is [_QuizActive].
class QuizView extends ConsumerStatefulWidget {
  const QuizView({
    super.key,
    required this.lessonId,
    required this.lesson,
    required this.questionIndex,
    required this.selectedAnswer,
    required this.showFeedback,
    required this.answers,
  });

  final String lessonId;
  final LessonEntity lesson;
  final int questionIndex;
  final int? selectedAnswer;
  final bool showFeedback;
  final List<int?> answers;

  @override
  ConsumerState<QuizView> createState() => _QuizViewState();
}

class _QuizViewState extends ConsumerState<QuizView> {
  Timer? _autoAdvanceTimer;

  @override
  void didUpdateWidget(QuizView oldWidget) {
    super.didUpdateWidget(oldWidget);

    // When feedback becomes visible, schedule auto-advance
    if (!oldWidget.showFeedback && widget.showFeedback) {
      _scheduleAutoAdvance();
    }

    // If question changed (auto-advance fired), cancel any lingering timer
    if (oldWidget.questionIndex != widget.questionIndex) {
      _autoAdvanceTimer?.cancel();
      _autoAdvanceTimer = null;
    }
  }

  @override
  void initState() {
    super.initState();
    // In case we mount into an already-feedback-showing state
    if (widget.showFeedback) {
      _scheduleAutoAdvance();
    }
  }

  void _scheduleAutoAdvance() {
    _autoAdvanceTimer?.cancel();
    _autoAdvanceTimer = Timer(AppDurations.kQuizAutoAdvance, () {
      if (mounted) {
        ref
            .read(lessonNotifierProvider(widget.lessonId).notifier)
            .nextQuestion();
      }
    });
  }

  @override
  void dispose() {
    _autoAdvanceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.lesson.quiz[widget.questionIndex];
    final total = widget.lesson.quiz.length;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Question ${widget.questionIndex + 1} of $total'),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          // Progress indicator
          LinearProgressIndicator(
            value: (widget.questionIndex + 1) / total,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    question.question,
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 24),
                  ..._buildOptions(context, question),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildOptions(
      BuildContext context, QuizQuestionEntity question) {
    return List.generate(question.options.length, (i) {
      final isSelected = widget.selectedAnswer == i;
      final isCorrect = question.answerIndex == i;

      Color? tileColor;
      if (widget.showFeedback) {
        if (isCorrect) {
          tileColor = Colors.green.shade100;
        } else if (isSelected && !isCorrect) {
          tileColor = Colors.red.shade100;
        }
      }

      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: ListTile(
          tileColor: tileColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(
              color: widget.showFeedback && isCorrect
                  ? Colors.green
                  : widget.showFeedback && isSelected
                      ? Colors.red
                      : Colors.grey.shade300,
            ),
          ),
          title: Text(question.options[i]),
          onTap: widget.showFeedback
              ? null
              : () => ref
                  .read(lessonNotifierProvider(widget.lessonId).notifier)
                  .selectAnswer(i),
        ),
      );
    });
  }
}

/// Standalone QuizScreen — can be pushed via GoRouter at '/quiz/:id'.
/// Delegates rendering to [QuizView] by watching lesson state.
class QuizScreen extends ConsumerWidget {
  const QuizScreen({super.key, required this.lessonId});

  final String lessonId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(lessonNotifierProvider(lessonId));

    return state.maybeWhen(
      quizActive: (lesson, questionIndex, selectedAnswer, showFeedback,
              answers) =>
          QuizView(
        lessonId: lessonId,
        lesson: lesson,
        questionIndex: questionIndex,
        selectedAnswer: selectedAnswer,
        showFeedback: showFeedback,
        answers: answers,
      ),
      orElse: () => Scaffold(
        appBar: AppBar(title: const Text('Quiz')),
        body: const Center(child: Text('No active quiz')),
      ),
    );
  }
}
