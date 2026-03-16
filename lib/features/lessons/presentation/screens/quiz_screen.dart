import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upskil_ai/core/constants/app_durations.dart';
import 'package:upskil_ai/core/theme/app_colors.dart';
import 'package:upskil_ai/core/theme/app_spacing.dart';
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
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Question ${widget.questionIndex + 1} of $total',
          style: theme.textTheme.titleLarge?.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppColors.surface,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          // ── Progress indicator ──
          LinearProgressIndicator(
            value: (widget.questionIndex + 1) / total,
            color: AppColors.primary,
            backgroundColor: AppColors.borderLight,
            minHeight: 4,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    question.question,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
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
    final theme = Theme.of(context);

    return List.generate(question.options.length, (i) {
      final isSelected = widget.selectedAnswer == i;
      final isCorrect = question.answerIndex == i;

      // Determine styling based on state
      Color bgColor = AppColors.surfaceMuted;
      Color borderColor = AppColors.border;
      Widget? trailingIcon;

      if (widget.showFeedback) {
        if (isCorrect) {
          bgColor = AppColors.success.withValues(alpha: 0.1);
          borderColor = AppColors.success;
          trailingIcon = const Icon(
            Icons.check_circle,
            color: AppColors.success,
            size: 22,
          );
        } else if (isSelected && !isCorrect) {
          bgColor = AppColors.error.withValues(alpha: 0.1);
          borderColor = AppColors.error;
          trailingIcon = const Icon(
            Icons.close,
            color: AppColors.error,
            size: 22,
          );
        }
      } else if (isSelected) {
        bgColor = AppColors.primary.withValues(alpha: 0.05);
        borderColor = AppColors.primary;
      }

      return Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Material(
          color: bgColor,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.md),
            onTap: widget.showFeedback
                ? null
                : () => ref
                    .read(lessonNotifierProvider(widget.lessonId).notifier)
                    .selectAnswer(i),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: borderColor, width: 1.5),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      question.options[i],
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  if (trailingIcon != null) ...[
                    const SizedBox(width: AppSpacing.sm),
                    trailingIcon,
                  ],
                ],
              ),
            ),
          ),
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
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(
            'Quiz',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
          ),
          backgroundColor: AppColors.surface,
          elevation: 0,
        ),
        body: const Center(
          child: Text(
            'No active quiz',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      ),
    );
  }
}
