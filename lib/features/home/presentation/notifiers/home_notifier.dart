import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upskil_ai/core/constants/app_routes.dart';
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
      final experienceLevel =
          (data['experienceLevel'] as String?) ?? 'beginner';

      // Determine today's lesson deterministically
      final track = (data['track'] as String?) ?? 'Mobile Development';
      final skills = CareerSkillMap.tracks[track] ?? ['basics'];
      final epoch = DateTime(2026, 1, 1);
      final rawDayIndex = DateTime.now().difference(epoch).inDays;
      final dayIndex = rawDayIndex < 0 ? 0 : rawDayIndex;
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
        experienceLevel: experienceLevel,
      );
    } on FirebaseException catch (e) {
      state = HomeState.error(
          message: e.message ?? AppStrings.firestoreWriteError);
    } catch (e) {
      state = const HomeState.error(message: AppStrings.lessonGenerationFailed);
    }
  }
}

final homeNotifierProvider =
    NotifierProvider<HomeNotifier, HomeState>(HomeNotifier.new);
