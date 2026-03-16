import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upskil_ai/core/providers/firestore_provider.dart';
import 'package:upskil_ai/features/profile/presentation/notifiers/profile_notifier.dart';
import 'package:upskil_ai/features/profile/presentation/notifiers/profile_state.dart';

void main() {
  group('ProfileNotifier', () {
    late FakeFirebaseFirestore fakeFirestore;
    late ProviderContainer container;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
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

    test('build() returns ProfileState.loading()', () {
      final state = container.read(profileNotifierProvider);
      expect(state, const ProfileState.loading());
    });

    test('loadProfile maps all Firestore fields to ProfileState.loaded',
        () async {
      SharedPreferences.setMockInitialValues(
          {'notifications_enabled': false});

      await fakeFirestore.collection('users').doc('u1').set({
        'displayName': 'Alice',
        'email': 'alice@test.com',
        'xp': 100,
        'streakDays': 5,
        'completedLessons': ['a', 'b'],
        'experienceLevel': 'intermediate',
      });

      await container
          .read(profileNotifierProvider.notifier)
          .loadProfile('u1');

      final state = container.read(profileNotifierProvider);
      expect(state, isA<ProfileStateLoaded>());
      final loaded = state as ProfileStateLoaded;
      expect(loaded.displayName, 'Alice');
      expect(loaded.email, 'alice@test.com');
      expect(loaded.xp, 100);
      expect(loaded.streakDays, 5);
      expect(loaded.completedLessons, 2);
      expect(loaded.experienceLevel, 'intermediate');
      expect(loaded.notificationsEnabled, false);
    });

    test('updateExperienceLevel writes to Firestore and reloads', () async {
      SharedPreferences.setMockInitialValues({});

      await fakeFirestore.collection('users').doc('u2').set({
        'displayName': 'Bob',
        'email': 'bob@test.com',
        'experienceLevel': 'beginner',
      });

      await container
          .read(profileNotifierProvider.notifier)
          .updateExperienceLevel('u2', 'advanced');

      // Verify Firestore was updated
      final doc =
          await fakeFirestore.collection('users').doc('u2').get();
      expect(doc.data()!['experienceLevel'], 'advanced');

      // Verify state is loaded with new level
      final state = container.read(profileNotifierProvider);
      expect(state, isA<ProfileStateLoaded>());
      expect((state as ProfileStateLoaded).experienceLevel, 'advanced');
    });

    test('toggleNotifications persists to SharedPreferences and updates state',
        () async {
      SharedPreferences.setMockInitialValues({});

      await fakeFirestore.collection('users').doc('u3').set({
        'displayName': 'Carol',
        'email': 'carol@test.com',
      });

      await container
          .read(profileNotifierProvider.notifier)
          .loadProfile('u3');

      // Initially true (default)
      final before = container.read(profileNotifierProvider);
      expect((before as ProfileStateLoaded).notificationsEnabled, true);

      // Toggle off
      await container
          .read(profileNotifierProvider.notifier)
          .toggleNotifications(false);

      final after = container.read(profileNotifierProvider);
      expect((after as ProfileStateLoaded).notificationsEnabled, false);

      // Verify SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('notifications_enabled'), false);
    });

    test('loadProfile defaults missing fields gracefully', () async {
      SharedPreferences.setMockInitialValues({});

      // Empty Firestore doc
      await fakeFirestore
          .collection('users')
          .doc('u4')
          .set(<String, dynamic>{});

      await container
          .read(profileNotifierProvider.notifier)
          .loadProfile('u4');

      final state = container.read(profileNotifierProvider);
      expect(state, isA<ProfileStateLoaded>());
      final loaded = state as ProfileStateLoaded;
      expect(loaded.displayName, 'Learner');
      expect(loaded.email, '');
      expect(loaded.xp, 0);
      expect(loaded.streakDays, 0);
      expect(loaded.completedLessons, 0);
      expect(loaded.experienceLevel, 'beginner');
      expect(loaded.notificationsEnabled, true);
    });
  });
}
