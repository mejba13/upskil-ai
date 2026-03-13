import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upskil_ai/core/constants/app_strings.dart';
import 'package:upskil_ai/core/providers/firestore_provider.dart';
import 'package:upskil_ai/features/home/presentation/notifiers/home_state.dart';
import 'package:upskil_ai/features/lessons/domain/lesson_id.dart';

class HomeNotifier extends Notifier<HomeState> {
  @override
  HomeState build() => const HomeState.loading();

  Future<void> loadHome(String uid) async {
    state = const HomeState.loading();
    try {
      final firestore = ref.read(firestoreProvider);
      final doc = await firestore.collection('users').doc(uid).get();
      final data = doc.data() ?? {};

      // Parse user stats
      final xp = (data['xp'] as int?) ?? 0;
      final streakDays = (data['streakDays'] as int?) ?? 0;
      final completedList = (data['completedLessons'] as List<dynamic>?) ?? [];
      final completedCount = completedList.length;
      final displayName = (data['displayName'] as String?) ?? 'Learner';

      // Determine today's lesson deterministically
      final track = (data['track'] as String?) ?? 'flutter';
      final skills = _defaultSkills(track);
      // Epoch: all day indices are calculated from this date.
      // Returns index 0 for any date before the epoch.
      final epoch = DateTime(2026, 1, 1);
      final rawDayIndex = DateTime.now().difference(epoch).inDays;
      final dayIndex = rawDayIndex < 0 ? 0 : rawDayIndex; // guard negative (pre-epoch dates)
      final skill = skills[dayIndex % skills.length];
      final lessonIndex = dayIndex ~/ skills.length;
      final dailyLessonId =
          lessonId(track: track, skill: skill, index: lessonIndex);

      state = HomeState.loaded(
        displayName: displayName,
        xp: xp,
        streakDays: streakDays,
        completedLessons: completedCount,
        dailyLessonId: dailyLessonId,
        dailyTrack: track,
        dailySkill: skill,
        dailyIndex: lessonIndex,
      );
    } on FirebaseException catch (e) {
      state = HomeState.error(
          message: e.message ?? AppStrings.firestoreWriteError);
    } catch (e) {
      state = const HomeState.error(message: AppStrings.lessonGenerationFailed);
    }
  }

  List<String> _defaultSkills(String track) {
    return switch (track) {
      'flutter' => [
          'widgets',
          'state_management',
          'navigation',
          'animations',
          'testing'
        ],
      'python' => [
          'variables',
          'functions',
          'classes',
          'modules',
          'testing'
        ],
      _ => ['basics', 'intermediate', 'advanced'],
    };
  }
}

final homeNotifierProvider =
    NotifierProvider<HomeNotifier, HomeState>(HomeNotifier.new);
