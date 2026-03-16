import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upskil_ai/core/providers/firestore_provider.dart';
import 'package:upskil_ai/features/auth/presentation/notifiers/auth_notifier.dart';
import 'package:upskil_ai/features/home/presentation/notifiers/home_notifier.dart';
import 'package:upskil_ai/features/profile/presentation/notifiers/profile_state.dart';

class ProfileNotifier extends Notifier<ProfileState> {
  @override
  ProfileState build() => const ProfileState.loading();

  Future<void> loadProfile(String uid) async {
    state = const ProfileState.loading();
    try {
      final firestore = ref.read(firestoreProvider);
      final doc = await firestore.collection('users').doc(uid).get();
      final data = doc.data() ?? {};

      final prefs = await SharedPreferences.getInstance();
      final notificationsEnabled =
          prefs.getBool('notifications_enabled') ?? true;

      state = ProfileState.loaded(
        displayName: (data['displayName'] as String?) ?? 'Learner',
        email: (data['email'] as String?) ?? '',
        xp: (data['xp'] as int?) ?? 0,
        streakDays: (data['streakDays'] as int?) ?? 0,
        completedLessons:
            ((data['completedLessons'] as List<dynamic>?) ?? []).length,
        experienceLevel:
            (data['experienceLevel'] as String?) ?? 'beginner',
        notificationsEnabled: notificationsEnabled,
      );
    } on FirebaseException catch (e) {
      state = ProfileState.error(
          message: e.message ?? 'Could not load profile.');
    } catch (e) {
      state = ProfileState.error(message: e.toString());
    }
  }

  Future<void> updateExperienceLevel(String uid, String level) async {
    state = const ProfileState.saving();
    try {
      final firestore = ref.read(firestoreProvider);
      await firestore
          .collection('users')
          .doc(uid)
          .update({'experienceLevel': level});
      await loadProfile(uid);
      ref.read(homeNotifierProvider.notifier).loadHome(uid);
    } on FirebaseException catch (e) {
      state = ProfileState.error(
          message: e.message ?? 'Could not update experience level.');
    }
  }

  Future<void> toggleNotifications(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', enabled);
    final current = state;
    if (current is ProfileStateLoaded) {
      state = current.copyWith(notificationsEnabled: enabled);
    }
  }

  Future<void> signOut() async {
    await ref.read(authNotifierProvider.notifier).signOut();
  }

  Future<void> changeEmail(
      String uid, String newEmail, String password) async {
    state = const ProfileState.saving();
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null || user.email == null) {
        state = const ProfileState.error(message: 'No authenticated user.');
        return;
      }
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: password,
      );
      await user.reauthenticateWithCredential(credential);
      await user.verifyBeforeUpdateEmail(newEmail);
      final firestore = ref.read(firestoreProvider);
      await firestore
          .collection('users')
          .doc(uid)
          .update({'email': newEmail});
      await loadProfile(uid);
    } on FirebaseAuthException catch (e) {
      state = ProfileState.error(
          message: e.message ?? 'Failed to change email.');
    }
  }

  Future<void> changePassword(
      String uid, String currentPassword, String newPassword) async {
    state = const ProfileState.saving();
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null || user.email == null) {
        state = const ProfileState.error(message: 'No authenticated user.');
        return;
      }
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);
      await loadProfile(uid);
    } on FirebaseAuthException catch (e) {
      state = ProfileState.error(
          message: e.message ?? 'Failed to change password.');
    }
  }

  Future<void> deleteAccount(String uid, String password) async {
    state = const ProfileState.saving();
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null || user.email == null) {
        state = const ProfileState.error(message: 'No authenticated user.');
        return;
      }
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: password,
      );
      await user.reauthenticateWithCredential(credential);
      final firestore = ref.read(firestoreProvider);
      await firestore.collection('users').doc(uid).delete();
      await user.delete();
    } on FirebaseAuthException catch (e) {
      state = ProfileState.error(
          message: e.message ?? 'Failed to delete account.');
    }
  }
}

final profileNotifierProvider =
    NotifierProvider<ProfileNotifier, ProfileState>(ProfileNotifier.new);
