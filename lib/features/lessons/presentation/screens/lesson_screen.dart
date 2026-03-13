import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upskil_ai/features/auth/presentation/notifiers/auth_notifier.dart';
import 'package:upskil_ai/features/lessons/domain/entities/lesson_entity.dart';
import 'package:upskil_ai/features/lessons/presentation/notifiers/lesson_notifier.dart';
import 'quiz_screen.dart';

class LessonScreen extends ConsumerStatefulWidget {
  const LessonScreen({
    super.key,
    required this.lessonId,
    required this.track,
    required this.skill,
    required this.index,
    required this.experienceLevel,
  });

  final String lessonId;
  final String track;
  final String skill;
  final int index;
  final String experienceLevel;

  @override
  ConsumerState<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends ConsumerState<LessonScreen> {
  @override
  void initState() {
    super.initState();
    // Load the lesson after the first frame so the provider is ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = ref.read(authNotifierProvider).valueOrNull?.uid;
      if (uid == null || uid.isEmpty) return;
      ref.read(lessonNotifierProvider(widget.lessonId).notifier).loadLesson(
            uid: uid,
            track: widget.track,
            skill: widget.skill,
            index: widget.index,
            experienceLevel: widget.experienceLevel,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(lessonNotifierProvider(widget.lessonId));

    return state.when(
      initial: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (message) => Scaffold(
        appBar: AppBar(title: const Text('Lesson')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(color: Colors.red),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    final uid =
                        ref.read(authNotifierProvider).valueOrNull?.uid;
                    if (uid == null || uid.isEmpty) return;
                    ref
                        .read(lessonNotifierProvider(widget.lessonId).notifier)
                        .loadLesson(
                          uid: uid,
                          track: widget.track,
                          skill: widget.skill,
                          index: widget.index,
                          experienceLevel: widget.experienceLevel,
                        );
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
      loaded: (lesson) => _LessonContent(
        lesson: lesson,
        onStartQuiz: () {
          ref
              .read(lessonNotifierProvider(widget.lessonId).notifier)
              .startQuiz();
        },
      ),
      quizActive: (lesson, questionIndex, selectedAnswer, showFeedback,
              answers) =>
          QuizView(
        lessonId: widget.lessonId,
        lesson: lesson,
        questionIndex: questionIndex,
        selectedAnswer: selectedAnswer,
        showFeedback: showFeedback,
        answers: answers,
      ),
      quizComplete: (lesson, score) => _QuizResult(
        lesson: lesson,
        score: score,
        onComplete: () async {
          final uid = ref.read(authNotifierProvider).valueOrNull?.uid;
          if (uid == null || uid.isEmpty) return;
          await ref
              .read(lessonNotifierProvider(widget.lessonId).notifier)
              .completeLesson(uid: uid, xpEarned: score * 2);
          if (context.mounted) Navigator.of(context).pop();
        },
        onRetry: () {
          ref
              .read(lessonNotifierProvider(widget.lessonId).notifier)
              .startQuiz();
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Lesson content widget
// ---------------------------------------------------------------------------

class _LessonContent extends StatelessWidget {
  const _LessonContent({
    required this.lesson,
    required this.onStartQuiz,
  });

  final LessonEntity lesson;
  final VoidCallback onStartQuiz;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          lesson.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header chips
            Wrap(
              spacing: 8,
              children: [
                Chip(label: Text('${lesson.readTimeMin} min read')),
                if (lesson.isCompleted)
                  const Chip(
                    label: Text('Completed'),
                    backgroundColor: Colors.green,
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Summary
            Text('Summary', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(lesson.summary, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 24),

            // Key Concepts
            Text('Key Concepts', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: lesson.keyConcepts
                  .map((c) => Chip(
                        label: Text(c),
                        shape: const StadiumBorder(
                          side: BorderSide(color: Colors.blueGrey),
                        ),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 24),

            // Code Example (omitted if empty)
            if (lesson.codeExample.isNotEmpty) ...[
              Text('Code Example', style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E1E),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SelectableText(
                  lesson.codeExample,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    color: Colors.white,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Project Task
            Text('Project Task', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(lesson.projectTask,
                    style: theme.textTheme.bodyMedium),
              ),
            ),
            const SizedBox(height: 32),

            // Start Quiz button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onStartQuiz,
                child: const Text('Take Quiz'),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Quiz result widget
// ---------------------------------------------------------------------------

class _QuizResult extends StatelessWidget {
  const _QuizResult({
    required this.lesson,
    required this.score,
    required this.onComplete,
    required this.onRetry,
  });

  final LessonEntity lesson;
  final int score;
  final Future<void> Function() onComplete;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final total = lesson.quiz.length;
    final passed = score / total >= 0.6;

    return Scaffold(
      appBar: AppBar(title: const Text('Quiz Result')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                passed ? 'Well done! +10 XP' : 'Almost! Review and try again',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                '$score / $total correct',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                passed ? 'Passed' : 'Failed',
                style: TextStyle(
                  color: passed ? Colors.green : Colors.red,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 32),
              if (passed)
                ElevatedButton(
                  onPressed: onComplete,
                  child: const Text('Done'),
                )
              else
                ElevatedButton(
                  onPressed: onRetry,
                  child: const Text('Try Again'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
