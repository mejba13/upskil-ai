# Upskil AI — Sprint 4: Firebase Wiring, Learn Tab & Full Profile Design Spec

**Date:** 2026-03-13
**Author:** Engr. Mejba Ahmed
**Status:** Approved
**Scope:** Phase 1, Sprint 4 (Weeks 7-8) — Firebase End-to-End Wiring + Learn Tab + Full Profile Screen

---

## 1. Overview

Sprint 4 makes the app functional with real data for the first time. It wires Firebase end-to-end (Auth + Firestore), builds a browseable Learn tab driven by `CareerSkillMap`, and delivers a full Profile screen with stats, settings, and account management (change email, change password, delete account).

**Deliverables:**
- Firebase project setup (documented manual steps + security rules)
- Uncomment and extend the `main.dart` Firebase init block with all Sprint 3-4 providers
- Assessment route guard in `app_router.dart`
- `learn/` feature module: `LearnState`, `LearnNotifier`, `LearnScreen` with per-track skill cards
- `profile/` feature module: `ProfileState`, `ProfileNotifier`, `ProfileScreen` with stats, settings, account management
- `experienceLevel` surfaced through `HomeState`, `LearnState`, and forwarded to `LessonScreen`
- TDD throughout: unit tests for all notifiers and the router redirect guard

---

## 2. Architecture

### 2.1 New Feature Modules

```
lib/features/
├── learn/
│   └── presentation/
│       ├── notifiers/
│       │   ├── learn_state.dart          # Freezed sealed class
│       │   └── learn_notifier.dart       # NotifierProvider<LearnNotifier, LearnState>
│       └── screens/
│           └── learn_screen.dart         # replaces placeholder
└── profile/
    └── presentation/
        ├── notifiers/
        │   ├── profile_state.dart        # Freezed sealed class
        │   └── profile_notifier.dart     # NotifierProvider<ProfileNotifier, ProfileState>
        └── screens/
            └── profile_screen.dart       # replaces placeholder
```

### 2.2 Modified Files

```
lib/main.dart                                          — Firebase init + all provider overrides
lib/core/router/app_router.dart                        — assessment redirect guard
lib/features/home/presentation/notifiers/home_state.dart      — add experienceLevel field
lib/features/home/presentation/notifiers/home_notifier.dart   — read experienceLevel from Firestore
lib/features/home/presentation/screens/home_screen.dart       — pass experienceLevel to lesson nav
lib/features/home/presentation/screens/learn_screen.dart      — remove (replaced by feature path)
lib/features/home/presentation/screens/profile_screen.dart    — remove (replaced by feature path)
```

### 2.3 New Test Files

```
test/features/learn/presentation/notifiers/learn_notifier_test.dart
test/features/profile/presentation/notifiers/profile_notifier_test.dart
test/core/router/app_router_redirect_test.dart
```

---

## §1 Firebase Wiring

### §1.1 Manual Setup (Five Required Steps)

These steps must be performed once by the developer before running the app on a real device or in release mode:

1. **Create Firebase project** — go to [console.firebase.google.com](https://console.firebase.google.com), create a new project named `upskil-ai`.
2. **Enable Auth providers** — in the Firebase console under Authentication → Sign-in method, enable: Email/Password, Google, Apple, GitHub.
3. **Create Firestore database** — in the Firebase console under Firestore Database, create a database starting in test mode, then apply the security rules from §1.2.
4. **Run `flutterfire configure`** — from the project root:
   ```bash
   flutterfire configure
   ```
   Select the `upskil-ai` project. This generates `lib/firebase_options.dart` and updates `android/`, `ios/`, `macos/`, and `web/` platform config files.
5. **Confirm `firebase_options.dart` is generated** — verify `lib/firebase_options.dart` exists and is not committed (add to `.gitignore` if it contains secret API keys; check Firebase docs on whether the generated file is safe to commit for your platform targets).

### §1.2 Firestore Security Rules

Apply the following rules in the Firebase console under Firestore Database → Rules:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
      match /lessons/{lessonId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
    }
  }
}
```

These rules enforce that:
- A signed-in user can only read and write their own `users/{uid}` document.
- A signed-in user can only read and write lesson cache documents under their own `users/{uid}/lessons/{lessonId}` subcollection.
- All other access is denied.

### §1.3 Code Changes — `lib/main.dart`

Replace the current stub `main()` with the full Firebase-initialised entry point by uncommenting and extending the existing commented block. The final `main.dart` structure:

```dart
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:upskil_ai/core/network/openai_client.dart';
import 'package:upskil_ai/core/providers/firestore_provider.dart';
import 'package:upskil_ai/features/auth/data/datasources/firebase_auth_datasource.dart';
import 'package:upskil_ai/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:upskil_ai/features/auth/domain/repositories/auth_repository.dart';
import 'package:upskil_ai/features/lessons/data/datasources/firestore_lesson_cache.dart';
import 'package:upskil_ai/features/lessons/data/datasources/openai_lesson_datasource.dart';
import 'package:upskil_ai/features/lessons/data/repositories/lesson_repository_impl.dart';
import 'package:upskil_ai/features/lessons/domain/repositories/lesson_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final firestore = FirebaseFirestore.instance;
  final openAIClient = buildOpenAIClient();

  runApp(
    ProviderScope(
      overrides: [
        firestoreProvider.overrideWithValue(firestore),
        openAIClientProvider.overrideWithValue(openAIClient),
        lessonRepositoryProvider.overrideWithValue(
          LessonRepositoryImpl(
            openaiDatasource: OpenAILessonDatasource(openAIClient),
            firestoreCache: FirestoreLessonCache(
              firestore: firestore,
              uid: '',   // uid is injected at call-time — see note below
            ),
            firestore: firestore,
          ),
        ),
        authRepositoryProvider.overrideWithValue(
          AuthRepositoryImpl(
            FirebaseAuthDataSource(
              firebaseAuth: FirebaseAuth.instance,
              firestore: firestore,
              googleSignIn: GoogleSignIn(),
            ),
          ),
        ),
      ],
      child: const UpSkilApp(),
    ),
  );
}
```

**Important — `uid` in `FirestoreLessonCache` constructor:**
`FirestoreLessonCache` accepts a `uid` parameter at construction time in the current stub. However, the authenticated user's UID is not known until after sign-in, which happens after `main()` runs. Two acceptable solutions:

- **Option A (preferred):** Change `FirestoreLessonCache` to accept `uid` on each method call (`get(uid, lessonId)` and `save(uid, lessonId, model)`) rather than in the constructor. Pass `''` or remove the constructor parameter. `LessonRepositoryImpl` already forwards `uid` from `getLesson({required String uid, ...})`, so the uid can be threaded through to the cache at call time.
- **Option B:** Construct `FirestoreLessonCache` with `uid: ''` as shown above and update the cache methods to accept `uid` as a parameter, ignoring the constructor-stored value.

Option A is the cleaner design and must be adopted when implementing `FirestoreLessonCache`.

### §1.4 Assessment Route Guard — `lib/core/router/app_router.dart`

Add one redirect case inside the existing `redirect` callback. Insert after the existing `// Signed in but onboarding not complete` block:

```dart
// Signed in and onboarding complete — redirect away from assessment
if (!user.isNewUser && location == AppRoutes.assessment) {
  return AppRoutes.home;
}
```

Full redirect logic after the change (all cases):

| Condition | Redirect to |
|---|---|
| `isLoading == true` | `null` (no redirect, wait) |
| `user == null` and on public route | `null` (allow) |
| `user == null` and not on public route | `AppRoutes.welcome` |
| `user.isNewUser == true` and `location != AppRoutes.assessment` | `AppRoutes.assessment` |
| `user.isNewUser == false` and `location == AppRoutes.assessment` | `AppRoutes.home` |
| `user.isNewUser == false` and on public route | `AppRoutes.home` |
| All other cases | `null` (allow) |

This guard prevents an already-onboarded user from navigating back to `/assessment` (e.g., via browser back, deep link, or stale route).

---

## §2 Learn Tab

### §2.1 Architecture

**`LearnState`** — Freezed sealed class in `lib/features/learn/presentation/notifiers/learn_state.dart`:

```dart
@freezed
sealed class LearnState with _$LearnState {
  const factory LearnState.loading() = LearnStateLoading;

  const factory LearnState.loaded({
    required String selectedTrack,
    required List<String> skills,
    required Set<String> completedLessonIds,
    required String experienceLevel,
  }) = LearnStateLoaded;

  const factory LearnState.error({required String message}) = LearnStateError;
}
```

**`learnNotifierProvider`** — registered in `lib/features/learn/presentation/notifiers/learn_notifier.dart`:

```dart
final learnNotifierProvider =
    NotifierProvider<LearnNotifier, LearnState>(LearnNotifier.new);
```

**`LearnNotifier`** — follows the same manual `Notifier` pattern as `HomeNotifier` (synchronous `build()` returning initial state, async load method):

```dart
class LearnNotifier extends Notifier<LearnState> {
  @override
  LearnState build() => const LearnState.loading();

  Future<void> loadLearn(String uid) async { ... }
  void selectTrack(String track) { ... }
}
```

`loadLearn(String uid)`:
1. Sets `state = const LearnState.loading()`.
2. Reads `firestoreProvider` via `ref.read(firestoreProvider)`.
3. Fetches `users/{uid}` document.
4. Reads `data['track']` (selectedTrack), `data['completedLessonIds']` (Set<String>), and `data['experienceLevel']`.
5. Resolves the skills list via `CareerSkillMap.tracks[selectedTrack] ?? []`.
6. Sets `state = LearnState.loaded(...)`.
7. On `FirebaseException`: sets `state = LearnState.error(message: e.message ?? AppStrings.firestoreWriteError)`.

`selectTrack(String track)`:
- If current state is `LearnState.loaded`, copies the loaded state replacing `selectedTrack` with `track` and replacing `skills` with `CareerSkillMap.tracks[track] ?? []`.
- Does not reload `completedLessonIds` from Firestore (already loaded).

### §2.2 LearnScreen Layout

`lib/features/learn/presentation/screens/learn_screen.dart` replaces the placeholder at `lib/features/home/presentation/screens/learn_screen.dart`.

The screen is a `ConsumerWidget` that watches `learnNotifierProvider`.

**State handling:**
- `LearnState.loading()` → centered `CircularProgressIndicator`
- `LearnState.error()` → centered error text + "Retry" `TextButton` that calls `notifier.loadLearn(uid)`
- `LearnState.loaded()` → full screen UI described below

**Full screen UI (loaded state):**

```
AppBar: "Learn"
──────────────────────────────────────────────
TabBar (scrollable)
  One tab per track key in CareerSkillMap.tracks
  (Mobile Development | Web Development | Data Science & AI |
   Backend Engineering | DevOps & Cloud | UI/UX Design | Cybersecurity)
──────────────────────────────────────────────
TabBarView
  Per tab: ListView of SkillCard widgets
    one card per skill in CareerSkillMap.tracks[track]
──────────────────────────────────────────────
BottomNavigationBar (via AppShell — not rendered by LearnScreen itself)
```

The `TabController` is driven by the track keys from `CareerSkillMap.tracks`. The selected tab index maps directly to the track at that index. On tab change, call `notifier.selectTrack(trackKey)`.

**`SkillCard` widget:**

```
Card (rounded, slight elevation)
├── Leading: track-color accent circle with skill initial
├── Title: skill name (e.g. "Flutter")
├── Subtitle: "Lesson 1"  (always index 0 for Sprint 4)
└── Trailing: green check Icon(Icons.check_circle) if lessonId is in completedLessonIds
             grey lock Icon(Icons.lock_outline) otherwise
```

Tapping a `SkillCard` navigates to `/lesson/$lessonId` with `extra`:

```dart
context.push(
  '/lesson/${lessonId(track: track, skill: skill, index: 0)}',
  extra: {
    'track': track,
    'skill': skill,
    'index': 0,
    'experienceLevel': state.experienceLevel,
  },
);
```

`lessonId` is computed using the existing `lessonId()` function from `lib/features/lessons/domain/lesson_id.dart`.

### §2.3 `experienceLevel` in `LearnState`

`LearnState.loaded` carries `required String experienceLevel` (already shown in §2.1). This field is:
- Read from `data['experienceLevel']` in `loadLearn`.
- Forwarded to the `LessonScreen` `extra` map when a `SkillCard` is tapped.
- Used to personalise lesson generation at the correct difficulty for the user.

---

## §3 Profile Screen

### §3.1 Architecture

**`ProfileState`** — Freezed sealed class in `lib/features/profile/presentation/notifiers/profile_state.dart`:

```dart
@freezed
sealed class ProfileState with _$ProfileState {
  const factory ProfileState.loading() = ProfileStateLoading;

  const factory ProfileState.loaded({
    required String displayName,
    required String email,
    required int xp,
    required int streakDays,
    required int completedLessons,
    required String experienceLevel,
    required bool notificationsEnabled,
  }) = ProfileStateLoaded;

  const factory ProfileState.saving() = ProfileStateSaving;

  const factory ProfileState.error({required String message}) = ProfileStateError;
}
```

The `saving()` state is used during async writes (e.g., `updateExperienceLevel`, `changeEmail`) to show a loading indicator and disable interactive elements, preventing double-submission.

**`profileNotifierProvider`** — registered in `lib/features/profile/presentation/notifiers/profile_notifier.dart`:

```dart
final profileNotifierProvider =
    NotifierProvider<ProfileNotifier, ProfileState>(ProfileNotifier.new);
```

**`ProfileNotifier`** — reads `firestoreProvider` and `authNotifierProvider`. Methods:

#### `loadProfile(String uid)`
1. `state = const ProfileState.loading()`
2. Read `users/{uid}` Firestore doc.
3. Read `notificationsEnabled` from `SharedPreferences` (key: `'notifications_enabled'`, default `true`).
4. Map to `ProfileState.loaded(...)`.
5. On error: `state = ProfileState.error(message: ...)`.

#### `updateExperienceLevel(String uid, String level)`
1. `state = const ProfileState.saving()`
2. Write `{'experienceLevel': level}` to `users/{uid}` via Firestore `update()`.
3. On success: reload profile via `loadProfile(uid)`.
4. After Firestore write completes, also trigger `ref.read(homeNotifierProvider.notifier).loadHome(uid)` so the Home tab reflects the updated level immediately.
5. On error: `state = ProfileState.error(message: ...)`.

#### `toggleNotifications(bool enabled)`
1. Persist to `SharedPreferences`: `prefs.setBool('notifications_enabled', enabled)`.
2. If current state is `ProfileState.loaded`, update in-place: `state = (state as ProfileStateLoaded).copyWith(notificationsEnabled: enabled)`.
3. No Firestore write needed for this setting.

#### `signOut()`
1. Call `ref.read(authNotifierProvider.notifier).signOut()`.
2. The auth state change triggers the `app_router.dart` redirect, which sends the user to `/welcome` automatically. No manual navigation needed.

#### `changeEmail(String uid, String newEmail, String password)`
1. `state = const ProfileState.saving()`
2. Re-authenticate the current Firebase Auth user with `EmailAuthProvider.credential(email: currentEmail, password: password)` via `user.reauthenticateWithCredential(...)`.
3. Call `user.verifyBeforeUpdateEmail(newEmail)` (Firebase sends a verification email; email only changes after the user clicks the link).
4. Write `{'email': newEmail}` to `users/{uid}` in Firestore (so the display is updated immediately, even before verification).
5. On success: `loadProfile(uid)`.
6. On `FirebaseAuthException`: `state = ProfileState.error(message: e.message ?? 'Failed to change email.')`.

#### `changePassword(String uid, String currentPassword, String newPassword)`
1. `state = const ProfileState.saving()`
2. Re-authenticate with `EmailAuthProvider.credential(email: currentEmail, password: currentPassword)`.
3. Call `user.updatePassword(newPassword)`.
4. On success: `loadProfile(uid)`.
5. On `FirebaseAuthException`: `state = ProfileState.error(message: e.message ?? 'Failed to change password.')`.

#### `deleteAccount(String uid, String password)`
1. `state = const ProfileState.saving()`
2. Re-authenticate with current credentials.
3. Delete Firestore doc: `firestore.collection('users').doc(uid).delete()`.
4. Delete Firebase Auth user: `user.delete()`.
5. On success: auth state clears automatically → router redirects to `/welcome`.
6. On `FirebaseAuthException`: `state = ProfileState.error(message: e.message ?? 'Failed to delete account.')`.

### §3.2 ProfileScreen Layout

`lib/features/profile/presentation/screens/profile_screen.dart` replaces the placeholder at `lib/features/home/presentation/screens/profile_screen.dart`.

**State handling:**
- `ProfileState.loading()` or `ProfileState.saving()` → full-screen `CircularProgressIndicator` centred
- `ProfileState.error()` → error text + "Retry" `TextButton`
- `ProfileState.loaded()` → three-section layout below

**Full screen layout (loaded state):**

```
AppBar: "Profile"
──────────────────────────────────────────────
SECTION 1 — Stats Card
  CircleAvatar (64px) with initials from displayName
  displayName (title style, centred)
  email (caption style, centred, grey)
  Row of chips (horizontal scroll if needed):
    XP chip:                "⚡ {xp} XP"
    Streak chip:            "🔥 {streakDays} days"
    Lessons chip:           "📚 {completedLessons} lessons"
──────────────────────────────────────────────
SECTION 2 — Settings
  ListTile header: "Settings"
  Experience Level:
    Text: "Experience Level"
    SegmentedButton<String> with three segments:
      'beginner'     → label "Beginner"
      'intermediate' → label "Intermediate"
      'advanced'     → label "Advanced"
    selected: {experienceLevel}
    onSelectionChanged: calls notifier.updateExperienceLevel(uid, selected)
  Notifications toggle:
    SwitchListTile(
      title: Text('Daily Reminders'),
      value: notificationsEnabled,
      onChanged: notifier.toggleNotifications,
    )
──────────────────────────────────────────────
SECTION 3 — Account
  ListTile header: "Account"
  ListTile: leading Icon(Icons.email_outlined),  title "Change Email",  onTap → _showChangeEmailDialog
  ListTile: leading Icon(Icons.lock_outline),    title "Change Password", onTap → _showChangePasswordDialog
  ListTile: leading Icon(Icons.logout, color: Colors.red), title Text("Sign Out", style: red), onTap → notifier.signOut()
  ListTile: leading Icon(Icons.delete_forever, color: Colors.red), title Text("Delete Account", style: red), onTap → _showDeleteAccountDialog
──────────────────────────────────────────────
```

### §3.3 Re-authentication Dialogs

All three destructive actions (Change Email, Change Password, Delete Account) require re-authentication. Each shows a `showDialog` before proceeding.

**`_showChangeEmailDialog(BuildContext context)`:**
```
AlertDialog
  title: "Change Email"
  content: Column
    TextField: New Email (keyboardType: emailAddress)
    TextField: Current Password (obscureText: true)
  actions:
    TextButton "Cancel" → Navigator.pop
    ElevatedButton "Confirm" → notifier.changeEmail(uid, newEmail, password)
```

**`_showChangePasswordDialog(BuildContext context)`:**
```
AlertDialog
  title: "Change Password"
  content: Column
    TextField: Current Password (obscureText: true)
    TextField: New Password (obscureText: true)
    TextField: Confirm New Password (obscureText: true)
  Validation: newPassword == confirmPassword before calling notifier
  actions:
    TextButton "Cancel" → Navigator.pop
    ElevatedButton "Confirm" → notifier.changePassword(uid, currentPassword, newPassword)
```

**`_showDeleteAccountDialog(BuildContext context)`:**
```
AlertDialog
  title: "Delete Account"
  content: Column
    Text: "This action is permanent and cannot be undone. All your data will be deleted."
    TextField: Password (obscureText: true) — to confirm identity
  actions:
    TextButton "Cancel" → Navigator.pop
    ElevatedButton "Delete" (red) → notifier.deleteAccount(uid, password)
```

All dialogs close themselves on success (the auth state change or profile reload handles the UI update). On error (`ProfileState.error`), a `SnackBar` is shown with the error message via a `ref.listen` in `ProfileScreen.build`.

### §3.4 `experienceLevel` Integration with HomeNotifier

When `ProfileNotifier.updateExperienceLevel` completes the Firestore write, it calls:

```dart
ref.read(homeNotifierProvider.notifier).loadHome(uid);
```

`HomeNotifier.loadHome` already reads `data['experienceLevel']` from the Firestore `users/{uid}` document (confirmed in the existing implementation). This triggers a reload of the Home tab with the new experience level, which propagates through to `LessonScreen` via `HomeScreen`'s navigation extra.

No additional inter-notifier communication is needed.

---

## §4 Fix `experienceLevel` in HomeNotifier

### §4.1 HomeState Update

Add `required String experienceLevel` to `HomeState.loaded` in `lib/features/home/presentation/notifiers/home_state.dart`:

```dart
const factory HomeState.loaded({
  required String displayName,
  required int xp,
  required int streakDays,
  required int completedLessons,
  required String dailyLessonId,
  required String dailyTrack,
  required String dailySkill,
  required int dailyIndex,
  required String experienceLevel,   // NEW
}) = HomeStateLoaded;
```

### §4.2 HomeNotifier Update

In `HomeNotifier.loadHome`, read `experienceLevel` from the Firestore doc:

```dart
final experienceLevel = (data['experienceLevel'] as String?) ?? 'beginner';
```

Pass it to `HomeState.loaded(experienceLevel: experienceLevel, ...)`.

Firestore field name: `'experienceLevel'` (camelCase, set during onboarding assessment in Sprint 1-2).

### §4.3 HomeScreen Navigation Update

In `HomeScreen`, when the user taps "Start Lesson" (daily lesson card) or a recommended `LessonCard`, the navigation extra must include `experienceLevel`:

```dart
context.push(
  '/lesson/$lessonId',
  extra: {
    'track': state.dailyTrack,
    'skill': state.dailySkill,
    'index': state.dailyIndex,
    'experienceLevel': state.experienceLevel,   // NEW
  },
);
```

This ensures `LessonScreen` passes the correct difficulty to `LessonRepositoryImpl.getLesson(experienceLevel: ...)` and ultimately to the OpenAI prompt.

---

## §5 Testing Strategy

All new code is TDD — write failing test first, implement, verify pass, commit.

| Test file | Tests |
|---|---|
| `test/features/learn/presentation/notifiers/learn_notifier_test.dart` | `loadLearn` populates skills from `CareerSkillMap` for user's track; `completedLessonIds` are correctly loaded from Firestore; `selectTrack` switches track and updates skills list without a Firestore read; `experienceLevel` is populated from Firestore doc; `FirebaseException` during `loadLearn` transitions to `LearnState.error` |
| `test/features/profile/presentation/notifiers/profile_notifier_test.dart` | `loadProfile` maps all Firestore fields to `ProfileState.loaded`; `updateExperienceLevel` writes to correct Firestore path, transitions through `saving` → `loaded`, and triggers `homeNotifierProvider.notifier.loadHome`; `toggleNotifications` updates `SharedPreferences` and updates state in-place; `signOut` delegates to `authNotifierProvider.notifier.signOut`; `deleteAccount` deletes Firestore doc then deletes Firebase Auth user |
| `test/core/router/app_router_redirect_test.dart` | Onboarded user (`isNewUser == false`) at `/assessment` is redirected to `/home`; unauthenticated user at `/assessment` is redirected to `/welcome`; new user (`isNewUser == true`) at `/home` is redirected to `/assessment`; onboarded user at `/home` is not redirected |

**Mock strategy (consistent with Sprint 1-3):**
- `mocktail` for repository/datasource interfaces and `AuthNotifier`
- `fake_cloud_firestore` for Firestore interactions in notifier tests
- `shared_preferences` test plugin for `SharedPreferences` mocking
- `ProviderContainer` with explicit `overrides` for all providers

---

## §6 File Structure Summary

### New files

| File | Purpose |
|---|---|
| `lib/features/learn/presentation/notifiers/learn_state.dart` | `LearnState` Freezed sealed class |
| `lib/features/learn/presentation/notifiers/learn_notifier.dart` | `LearnNotifier` + `learnNotifierProvider` |
| `lib/features/learn/presentation/screens/learn_screen.dart` | Full Learn tab implementation |
| `lib/features/profile/presentation/notifiers/profile_state.dart` | `ProfileState` Freezed sealed class |
| `lib/features/profile/presentation/notifiers/profile_notifier.dart` | `ProfileNotifier` + `profileNotifierProvider` |
| `lib/features/profile/presentation/screens/profile_screen.dart` | Full Profile screen implementation |
| `test/features/learn/presentation/notifiers/learn_notifier_test.dart` | Learn notifier unit tests |
| `test/features/profile/presentation/notifiers/profile_notifier_test.dart` | Profile notifier unit tests |
| `test/core/router/app_router_redirect_test.dart` | Router redirect guard tests |

### Modified files

| File | Change |
|---|---|
| `lib/main.dart` | Uncomment + extend Firebase init block; add all provider overrides |
| `lib/core/router/app_router.dart` | Add assessment redirect guard for onboarded users |
| `lib/features/home/presentation/notifiers/home_state.dart` | Add `experienceLevel` field to `HomeState.loaded` |
| `lib/features/home/presentation/notifiers/home_notifier.dart` | Read `experienceLevel` from Firestore, pass to `HomeState.loaded` |
| `lib/features/home/presentation/screens/home_screen.dart` | Forward `experienceLevel` in lesson navigation extras |
| `lib/features/home/presentation/screens/learn_screen.dart` | Remove placeholder (replaced by feature path) |
| `lib/features/home/presentation/screens/profile_screen.dart` | Remove placeholder (replaced by feature path) |
| `lib/features/lessons/data/datasources/firestore_lesson_cache.dart` | Change `uid` from constructor param to per-method param (Option A) |

---

## §7 Firestore Schema Reference

**`users/{uid}` document fields used in Sprint 4:**

| Field | Type | Set by | Read by |
|---|---|---|---|
| `displayName` | string | Auth sign-up / onboarding | ProfileNotifier, HomeNotifier |
| `email` | string | Auth sign-up / `changeEmail` | ProfileNotifier |
| `xp` | number | `markLessonComplete` (Sprint 3) | ProfileNotifier, HomeNotifier |
| `streakDays` | number | `markLessonComplete` (Sprint 3) | ProfileNotifier, HomeNotifier |
| `completedLessons` | number | `markLessonComplete` (Sprint 3) | ProfileNotifier, HomeNotifier |
| `completedLessonIds` | string[] | `markLessonComplete` (Sprint 3) | LearnNotifier |
| `track` | string | Onboarding assessment (Sprint 1-2) | HomeNotifier, LearnNotifier |
| `experienceLevel` | string | Onboarding assessment (Sprint 1-2); updated by ProfileNotifier | HomeNotifier, LearnNotifier, ProfileNotifier |

No new top-level Firestore fields are introduced in Sprint 4. The `users/{uid}/lessons/{lessonId}` subcollection from Sprint 3 is unchanged.

---

## §8 Out of Scope (Sprint 4)

- Push notification delivery (APNs / FCM token registration)
- Streak freeze / XP shop / leaderboards
- Lesson sharing / social features
- Offline-first caching with Drift
- Real-time cross-device progress sync
- Cloud Functions for OpenAI API key proxying (security hardening)
- Social auth flows for Google / Apple / GitHub on ProfileScreen (Sprint 5+)
- Password reset via email (Firebase `sendPasswordResetEmail`) — deferred to Sprint 5
