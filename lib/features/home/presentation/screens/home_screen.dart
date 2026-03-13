import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:upskil_ai/features/auth/presentation/notifiers/auth_notifier.dart';
import 'package:upskil_ai/features/home/presentation/notifiers/home_notifier.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = ref.read(authNotifierProvider).valueOrNull?.uid;
      if (uid != null && uid.isNotEmpty) {
        ref.read(homeNotifierProvider.notifier).loadHome(uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(homeNotifierProvider);
    return Scaffold(
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (msg) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(msg),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  final uid = ref.read(authNotifierProvider).valueOrNull?.uid;
                  if (uid != null && uid.isNotEmpty) {
                    ref.read(homeNotifierProvider.notifier).loadHome(uid);
                  }
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        loaded: (
          displayName,
          xp,
          streakDays,
          completedLessons,
          dailyLessonId,
          dailyTrack,
          dailySkill,
          dailyIndex,
        ) =>
            _HomeContent(
          displayName: displayName,
          xp: xp,
          streakDays: streakDays,
          completedLessons: completedLessons,
          dailyLessonId: dailyLessonId,
          dailyTrack: dailyTrack,
          dailySkill: dailySkill,
          dailyIndex: dailyIndex,
        ),
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({
    required this.displayName,
    required this.xp,
    required this.streakDays,
    required this.completedLessons,
    required this.dailyLessonId,
    required this.dailyTrack,
    required this.dailySkill,
    required this.dailyIndex,
  });

  final String displayName;
  final int xp;
  final int streakDays;
  final int completedLessons;
  final String dailyLessonId;
  final String dailyTrack;
  final String dailySkill;
  final int dailyIndex;

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Greeting
            Text(
              '${_greeting()}, $displayName!',
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Stats row
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(
                  avatar: const Icon(Icons.star, size: 16),
                  label: Text('$xp XP'),
                ),
                Chip(
                  avatar: const Icon(Icons.local_fire_department, size: 16),
                  label: Text('$streakDays-day streak'),
                ),
                Chip(
                  avatar: const Icon(Icons.check_circle, size: 16),
                  label: Text('$completedLessons done'),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Today's Lesson card
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Today's Lesson",
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Chip(
                          label: Text(dailyTrack),
                          visualDensity: VisualDensity.compact,
                        ),
                        const SizedBox(width: 8),
                        Chip(
                          label: Text(dailySkill),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          context.push(
                            '/lesson/$dailyLessonId',
                            extra: {
                              'track': dailyTrack,
                              'skill': dailySkill,
                              'index': dailyIndex,
                              'experienceLevel': 'beginner',
                            },
                          );
                        },
                        child: const Text('Start Lesson'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
