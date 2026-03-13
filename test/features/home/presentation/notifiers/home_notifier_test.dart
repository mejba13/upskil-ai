import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upskil_ai/core/providers/firestore_provider.dart';
import 'package:upskil_ai/features/home/presentation/notifiers/home_notifier.dart';
import 'package:upskil_ai/features/home/presentation/notifiers/home_state.dart';
import 'package:upskil_ai/features/lessons/domain/lesson_id.dart';

void main() {
  group('HomeNotifier', () {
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

    test('build() returns HomeState.loading()', () {
      final state = container.read(homeNotifierProvider);
      expect(state, const HomeState.loading());
    });

    test('loadHome() transitions to loaded with correct stats', () async {
      await fakeFirestore.collection('users').doc('user123').set({
        'displayName': 'Alice',
        'xp': 50,
        'streakDays': 7,
        'completedLessons': ['lesson1', 'lesson2', 'lesson3'],
        'track': 'flutter',
      });

      await container
          .read(homeNotifierProvider.notifier)
          .loadHome('user123');

      final state = container.read(homeNotifierProvider);
      state.when(
        loading: () => fail('expected loaded'),
        error: (msg) => fail('expected loaded, got error: $msg'),
        loaded: (
          displayName,
          xp,
          streakDays,
          completedLessons,
          dailyLessonId,
          dailyTrack,
          dailySkill,
          dailyIndex,
        ) {
          expect(displayName, 'Alice');
          expect(xp, 50);
          expect(streakDays, 7);
          expect(completedLessons, 3);
          expect(dailyTrack, 'flutter');
        },
      );
    });

    test(
        'loadHome() with non-existent document loads with default values',
        () async {
      // No document in Firestore — fake_cloud_firestore returns empty data
      await container
          .read(homeNotifierProvider.notifier)
          .loadHome('nonexistent_user');

      final state = container.read(homeNotifierProvider);
      state.when(
        loading: () => fail('expected loaded or error'),
        error: (msg) {
          // Acceptable if Firestore throws — but fake returns empty doc
          fail('unexpected error: $msg');
        },
        loaded: (displayName, xp, streakDays, completedLessons,
            dailyLessonId, dailyTrack, dailySkill, dailyIndex) {
          expect(displayName, 'Learner');
          expect(xp, 0);
          expect(streakDays, 0);
          expect(completedLessons, 0);
        },
      );
    });

    test('daily lesson skill is deterministic (same day → same result)',
        () async {
      await fakeFirestore.collection('users').doc('user_det').set({
        'track': 'flutter',
      });

      await container
          .read(homeNotifierProvider.notifier)
          .loadHome('user_det');
      final state1 = container.read(homeNotifierProvider);

      await container
          .read(homeNotifierProvider.notifier)
          .loadHome('user_det');
      final state2 = container.read(homeNotifierProvider);

      String? skill1;
      String? skill2;
      state1.whenOrNull(
          loaded: (_, __, ___, ____, _____, ______, skill, _______) =>
              skill1 = skill);
      state2.whenOrNull(
          loaded: (_, __, ___, ____, _____, ______, skill, _______) =>
              skill2 = skill);

      expect(skill1, isNotNull);
      expect(skill1, skill2);
    });

    test('daily lesson id matches lessonId function output', () async {
      await fakeFirestore.collection('users').doc('user_id').set({
        'track': 'python',
      });

      await container
          .read(homeNotifierProvider.notifier)
          .loadHome('user_id');

      final state = container.read(homeNotifierProvider);
      state.whenOrNull(
        loaded: (_, __, ___, ____, dailyLessonId, dailyTrack, dailySkill,
            dailyIndex) {
          final expectedId = lessonId(
            track: dailyTrack,
            skill: dailySkill,
            index: dailyIndex,
          );
          expect(dailyLessonId, expectedId);
        },
      );
    });
  });
}
