import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upskil_ai/core/constants/app_routes.dart';
import 'package:upskil_ai/core/constants/app_strings.dart';
import 'package:upskil_ai/core/providers/firestore_provider.dart';
import 'package:upskil_ai/features/learn/presentation/notifiers/learn_state.dart';

class LearnNotifier extends Notifier<LearnState> {
  @override
  LearnState build() => const LearnState.loading();

  Future<void> loadLearn(String uid) async {
    state = const LearnState.loading();
    try {
      final firestore = ref.read(firestoreProvider);
      final doc = await firestore.collection('users').doc(uid).get();
      final data = doc.data() ?? {};

      final selectedTrack =
          (data['track'] as String?) ?? 'Mobile Development';
      final completedLessonIds =
          ((data['completedLessonIds'] as List<dynamic>?) ?? [])
              .cast<String>()
              .toSet();
      final experienceLevel =
          (data['experienceLevel'] as String?) ?? 'beginner';
      final skills = CareerSkillMap.tracks[selectedTrack] ?? [];

      state = LearnState.loaded(
        selectedTrack: selectedTrack,
        skills: skills,
        completedLessonIds: completedLessonIds,
        experienceLevel: experienceLevel,
      );
    } on FirebaseException catch (e) {
      state = LearnState.error(
          message: e.message ?? AppStrings.firestoreWriteError);
    }
  }

  void selectTrack(String track) {
    final current = state;
    if (current is LearnStateLoaded) {
      state = current.copyWith(
        selectedTrack: track,
        skills: CareerSkillMap.tracks[track] ?? [],
      );
    }
  }
}

final learnNotifierProvider =
    NotifierProvider<LearnNotifier, LearnState>(LearnNotifier.new);
