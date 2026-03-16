import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upskil_ai/core/constants/app_routes.dart';
import 'package:upskil_ai/core/providers/firestore_provider.dart';
import 'package:upskil_ai/features/learn/presentation/notifiers/learn_notifier.dart';
import 'package:upskil_ai/features/learn/presentation/notifiers/learn_state.dart';

void main() {
  group('LearnNotifier', () {
    late FakeFirebaseFirestore fakeFirestore;
    late ProviderContainer container;

    setUp(() {
      fakeFirestore = FakeFirebaseFirestore();
      container = ProviderContainer(
        overrides: [
          firestoreProvider.overrideWithValue(fakeFirestore),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('build() returns LearnState.loading()', () {
      final state = container.read(learnNotifierProvider);
      expect(state, const LearnState.loading());
    });

    test('loadLearn populates skills from CareerSkillMap for user track',
        () async {
      await fakeFirestore.collection('users').doc('u1').set({
        'track': 'Mobile Development',
        'experienceLevel': 'beginner',
        'completedLessonIds': ['some_id'],
      });

      await container
          .read(learnNotifierProvider.notifier)
          .loadLearn('u1');

      final state = container.read(learnNotifierProvider);
      expect(state, isA<LearnStateLoaded>());
      final loaded = state as LearnStateLoaded;
      expect(loaded.selectedTrack, 'Mobile Development');
      expect(loaded.skills, CareerSkillMap.tracks['Mobile Development']);
      expect(loaded.completedLessonIds, {'some_id'});
      expect(loaded.experienceLevel, 'beginner');
    });

    test('loadLearn defaults experienceLevel to beginner when absent',
        () async {
      await fakeFirestore.collection('users').doc('u2').set({
        'track': 'Web Development',
      });

      await container
          .read(learnNotifierProvider.notifier)
          .loadLearn('u2');

      final state = container.read(learnNotifierProvider);
      expect(state, isA<LearnStateLoaded>());
      final loaded = state as LearnStateLoaded;
      expect(loaded.experienceLevel, 'beginner');
      expect(loaded.completedLessonIds, isEmpty);
    });

    test('selectTrack switches track and updates skills without Firestore read',
        () async {
      await fakeFirestore.collection('users').doc('u3').set({
        'track': 'Mobile Development',
        'experienceLevel': 'intermediate',
      });

      await container
          .read(learnNotifierProvider.notifier)
          .loadLearn('u3');

      container
          .read(learnNotifierProvider.notifier)
          .selectTrack('Data Science & AI');

      final state = container.read(learnNotifierProvider);
      expect(state, isA<LearnStateLoaded>());
      final loaded = state as LearnStateLoaded;
      expect(loaded.selectedTrack, 'Data Science & AI');
      expect(loaded.skills, CareerSkillMap.tracks['Data Science & AI']);
      // experienceLevel preserved
      expect(loaded.experienceLevel, 'intermediate');
    });

    test('selectTrack does nothing when state is not loaded', () {
      container
          .read(learnNotifierProvider.notifier)
          .selectTrack('Web Development');
      expect(
          container.read(learnNotifierProvider), const LearnState.loading());
    });
  });
}
