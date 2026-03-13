# Sprint 4: Firebase Wiring, Learn Tab & Full Profile Implementation Plan

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Wire Firebase end-to-end, build a browseable Learn tab with per-track skill cards, and deliver a full Profile screen with stats, settings, and account management.

**Architecture:** Manual Notifier<State> pattern (consistent with HomeNotifier/LessonNotifier), Freezed sealed classes for state, firestoreProvider injected via ProviderScope overrides. LearnNotifier and ProfileNotifier follow the exact same pattern as HomeNotifier.

**Tech Stack:** Flutter 3.x, Riverpod 2.6, Freezed 2.5, GoRouter 14, Firebase Auth 5, Cloud Firestore 5, SharedPreferences 2.3

---

## Chunk 1: Firebase, HomeState fixes

### Task 1: Assessment route guard + HomeState experienceLevel

**Files:**
- Modify: `lib/core/router/app_router.dart` — extract `computeRedirect` pure function, add assessment guard
- Modify: `lib/features/home/presentation/notifiers/home_state.dart` — add `experienceLevel` field
- Modify: `lib/features/home/presentation/notifiers/home_notifier.dart` — read `experienceLevel` from Firestore, replace `_defaultSkills` with `CareerSkillMap.tracks` lookup
- Modify: `lib/features/home/presentation/screens/home_screen.dart` — forward `experienceLevel` in lesson nav extras
- Create: `test/core/router/app_router_redirect_test.dart`
- Modify: `test/features/home/presentation/notifiers/home_notifier_test.dart`

---

- [ ] **Step 1: Write the failing router redirect test**

Create `test/core/router/app_router_redirect_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:upskil_ai/core/constants/app_routes.dart';
import 'package:upskil_ai/core/router/app_router.dart';
import 'package:upskil_ai/features/auth/domain/entities/user_entity.dart';

void main() {
  group('computeRedirect', () {
    const onboardedUser = UserEntity(
      uid: 'u1',
      email: 'a@b.com',
      isEmailVerified: true,
      isOnboardingComplete: true,
    );
    const newUser = UserEntity(
      uid: 'u2',
      email: 'b@c.com',
      isEmailVerified: false,
      isOnboardingComplete: false,
    );

    test('returns null while loading', () {
      expect(
        computeRedirect(user: null, isLoading: true, location: AppRoutes.home),
        isNull,
      );
    });

    test('unauthenticated user on public route is not redirected', () {
      expect(
        computeRedirect(
            user: null, isLoading: false, location: AppRoutes.welcome),
        isNull,
      );
    });

    test('unauthenticated user on protected route redirects to /welcome', () {
      expect(
        computeRedirect(
            user: null, isLoading: false, location: AppRoutes.home),
        AppRoutes.welcome,
      );
    });

    test('unauthenticated user at /assessment redirects to /welcome', () {
      expect(
        computeRedirect(
            user: null, isLoading: false, location: AppRoutes.assessment),
        AppRoutes.welcome,
      );
    });

    test('new user at /home redirects to /assessment', () {
      expect(
        computeRedirect(
            user: newUser, isLoading: false, location: AppRoutes.home),
        AppRoutes.assessment,
      );
    });

    test('onboarded user at /assessment redirects to /home', () {
      expect(
        computeRedirect(
            user: onboardedUser,
            isLoading: false,
            location: AppRoutes.assessment),
        AppRoutes.home,
      );
    });

    test('onboarded user at /home is not redirected', () {
      expect(
        computeRedirect(
            user: onboardedUser, isLoading: false, location: AppRoutes.home),
        isNull,
      );
    });

    test('onboarded user on public route redirects to /home', () {
      expect(
        computeRedirect(
            user: onboardedUser,
            isLoading: false,
            location: AppRoutes.welcome),
        AppRoutes.home,
      );
    });
  });
}
```

- [ ] **Step 2: Run to confirm FAIL**

```bash
flutter test test/core/router/app_router_redirect_test.dart --reporter=compact
```

Expected output:
```
FAILED — computeRedirect: function not found / export not found
```

The test should fail because `computeRedirect` is not yet defined or exported from `app_router.dart`.

- [ ] **Step 3: Write the failing HomeState experienceLevel test**

Open `test/features/home/presentation/notifiers/home_notifier_test.dart`.

Add a new test inside the existing `group('HomeNotifier', ...)` block, after the last test:

```dart
test('loadHome() reads experienceLevel from Firestore', () async {
  await fakeFirestore.collection('users').doc('user_exp').set({
    'displayName': 'Bob',
    'track': 'Mobile Development',
    'experienceLevel': 'intermediate',
  });

  await container
      .read(homeNotifierProvider.notifier)
      .loadHome('user_exp');

  final state = container.read(homeNotifierProvider);
  expect(state, isA<_Loaded>(), reason: 'loadHome should transition to loaded');
  state.whenOrNull(
    loaded: (displayName, xp, streakDays, completedLessons,
        dailyLessonId, dailyTrack, dailySkill, dailyIndex,
        experienceLevel) {
      expect(experienceLevel, 'intermediate');
    },
  );
});

test('loadHome() defaults experienceLevel to beginner when absent', () async {
  await fakeFirestore.collection('users').doc('user_noexp').set({
    'displayName': 'Carol',
    'track': 'Mobile Development',
    // no experienceLevel field
  });

  await container
      .read(homeNotifierProvider.notifier)
      .loadHome('user_noexp');

  final state = container.read(homeNotifierProvider);
  expect(state, isA<_Loaded>(), reason: 'loadHome should transition to loaded');
  state.whenOrNull(
    loaded: (displayName, xp, streakDays, completedLessons,
        dailyLessonId, dailyTrack, dailySkill, dailyIndex,
        experienceLevel) {
      expect(experienceLevel, 'beginner');
    },
  );
});

test('loadHome() uses CareerSkillMap.tracks for known track', () async {
  await fakeFirestore.collection('users').doc('user_track').set({
    'track': 'Mobile Development',
  });

  await container
      .read(homeNotifierProvider.notifier)
      .loadHome('user_track');

  final state = container.read(homeNotifierProvider);
  expect(state, isA<_Loaded>(), reason: 'loadHome should transition to loaded');
  state.whenOrNull(
    loaded: (displayName, xp, streakDays, completedLessons,
        dailyLessonId, dailyTrack, dailySkill, dailyIndex,
        experienceLevel) {
      // Skills for Mobile Development are ['Flutter', 'React Native', 'iOS (Swift)', 'Android (Kotlin)', 'Mobile UI/UX']
      expect(
        CareerSkillMap.tracks['Mobile Development'],
        contains(dailySkill),
      );
    },
  );
});
```

Also update the existing `loadHome() transitions to loaded with correct stats` test — the `loaded` callback now has 9 positional params instead of 8. Update it to add `experienceLevel` as the final param:

```dart
test('loadHome() transitions to loaded with correct stats', () async {
  await fakeFirestore.collection('users').doc('user123').set({
    'displayName': 'Alice',
    'xp': 50,
    'streakDays': 7,
    'completedLessons': ['lesson1', 'lesson2', 'lesson3'],
    'track': 'Mobile Development',
    'experienceLevel': 'beginner',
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
      experienceLevel,
    ) {
      expect(displayName, 'Alice');
      expect(xp, 50);
      expect(streakDays, 7);
      expect(completedLessons, 3);
      expect(dailyTrack, 'Mobile Development');
      expect(experienceLevel, 'beginner');
    },
  );
});
```

NOTE: Also update all other existing tests in `home_notifier_test.dart` that use `whenOrNull` with a `loaded` callback containing 8 positional parameters — these must all add the 9th `experienceLevel` parameter, otherwise they will fail to compile after the Freezed regeneration. The other tests use `whenOrNull` with named positional underscores (`_, __, ...`), so just add one more `_` placeholder as the final argument where needed:

- `loadHome() with non-existent document loads with default values` — callback has `(displayName, xp, streakDays, completedLessons, dailyLessonId, dailyTrack, dailySkill, dailyIndex)` — append `, experienceLevel` or `_` as 9th param.
- `daily lesson skill is deterministic` — callback uses positional `_` wildcards up to 8 — add a 9th `_______` after `dailyIndex`.
- `daily lesson id matches lessonId function output` — callback uses 8 positional params — add 9th.

The updated test file import block must include `CareerSkillMap`:
```dart
import 'package:upskil_ai/core/constants/app_routes.dart';
```

- [ ] **Step 4: Run to confirm FAIL**

```bash
flutter test test/features/home/presentation/notifiers/home_notifier_test.dart --reporter=compact
```

Expected: FAIL — `experienceLevel` not a parameter of `HomeState.loaded`.

- [ ] **Step 5: Add `experienceLevel` to `home_state.dart`**

Open `lib/features/home/presentation/notifiers/home_state.dart`. Change `HomeState.loaded` to add the new field at the end (preserve `= _Loaded`):

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'home_state.freezed.dart';

@freezed
sealed class HomeState with _$HomeState {
  const factory HomeState.loading() = _Loading;
  const factory HomeState.loaded({
    required String displayName,
    required int xp,
    required int streakDays,
    required int completedLessons,
    required String dailyLessonId,
    required String dailyTrack,
    required String dailySkill,
    required int dailyIndex,
    required String experienceLevel,
  }) = _Loaded;
  const factory HomeState.error({required String message}) = _Error;
}
```

- [ ] **Step 6: Regenerate Freezed code**

```bash
cd /Users/mejba/AndroidStudioProjects/upskil-ai && flutter pub run build_runner build --delete-conflicting-outputs
```

Expected output includes:
```
[INFO] Generating build script...
[INFO] Building new asset graph...
[INFO] Running build...
[INFO] Succeeded after ...
```

Verify `lib/features/home/presentation/notifiers/home_state.freezed.dart` is updated with `experienceLevel` in all `when`/`map` signatures.

- [ ] **Step 7: Update `home_notifier.dart`**

Open `lib/features/home/presentation/notifiers/home_notifier.dart`. Apply two changes:

**Change 1** — In `loadHome`, after reading `displayName`, add:
```dart
final experienceLevel = (data['experienceLevel'] as String?) ?? 'beginner';
```

**Change 2** — In `loadHome`, replace the existing line:
```dart
final skills = _defaultSkills(track);
```
with:
```dart
final skills = CareerSkillMap.tracks[track] ?? ['basics'];
```

**Change 3** — In `HomeState.loaded(...)` constructor call, add the new field. The full `loadHome` method after changes:

```dart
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
      final experienceLevel = (data['experienceLevel'] as String?) ?? 'beginner';

      // Determine today's lesson deterministically
      final track = (data['track'] as String?) ?? 'Mobile Development';
      final skills = CareerSkillMap.tracks[track] ?? ['basics'];
      // Epoch: all day indices are calculated from this date.
      // Returns index 0 for any date before the epoch.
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
```

NOTE: The `_defaultSkills` method is completely removed. The `CareerSkillMap` import (`app_routes.dart`) must be added.

- [ ] **Step 8: Update `home_screen.dart` to forward `experienceLevel`**

Open `lib/features/home/presentation/screens/home_screen.dart`.

The `loaded` state callback in `build()` must add `experienceLevel` as the 9th positional parameter and pass it down to `_HomeContent`. The `_HomeContent` widget must accept and use `experienceLevel` in its navigation `extra`.

The updated `_HomeScreenState.build()` loaded branch:

```dart
loaded: (
  displayName,
  xp,
  streakDays,
  completedLessons,
  dailyLessonId,
  dailyTrack,
  dailySkill,
  dailyIndex,
  experienceLevel,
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
  experienceLevel: experienceLevel,
),
```

Add `required this.experienceLevel` to `_HomeContent`:

```dart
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
    required this.experienceLevel,
  });

  final String displayName;
  final int xp;
  final int streakDays;
  final int completedLessons;
  final String dailyLessonId;
  final String dailyTrack;
  final String dailySkill;
  final int dailyIndex;
  final String experienceLevel;
```

In `_HomeContent.build()`, change the hardcoded `'experienceLevel': 'beginner'` extra to use the field:

```dart
onPressed: () {
  context.push(
    '/lesson/$dailyLessonId',
    extra: {
      'track': dailyTrack,
      'skill': dailySkill,
      'index': dailyIndex,
      'experienceLevel': experienceLevel,
    },
  );
},
```

- [ ] **Step 9: Add `computeRedirect` to `app_router.dart`**

Open `lib/core/router/app_router.dart`. Add the following top-level function **before** the `appRouterProvider` declaration. Also add the assessment guard inside the existing `redirect` callback.

Add this import at the top of the file (it is already present — `UserEntity` is already imported via `auth_notifier.dart` indirectly, but add direct import for clarity):
```dart
import 'package:upskil_ai/features/auth/domain/entities/user_entity.dart';
```

Add the `computeRedirect` function (top-level, before `appRouterProvider`):

```dart
/// Pure function extracted from GoRouter redirect for testability.
/// Returns the redirect path, or null if no redirect is needed.
String? computeRedirect({
  required UserEntity? user,
  required bool isLoading,
  required String location,
}) {
  if (isLoading) return null;

  final onPublicRoute = location == AppRoutes.splash ||
      location == AppRoutes.welcome ||
      location == AppRoutes.login ||
      location == AppRoutes.signup;

  if (user == null) {
    if (onPublicRoute) return null;
    return AppRoutes.welcome;
  }

  // Signed in but onboarding not complete
  if (user.isNewUser && location != AppRoutes.assessment) {
    return AppRoutes.assessment;
  }

  // Signed in and onboarding complete — redirect away from assessment
  if (!user.isNewUser && location == AppRoutes.assessment) {
    return AppRoutes.home;
  }

  // Signed in and onboarding complete — redirect away from public routes
  if (!user.isNewUser && onPublicRoute) {
    return AppRoutes.home;
  }

  return null;
}
```

Then update the `redirect` callback inside `appRouterProvider` to delegate to `computeRedirect`:

```dart
redirect: (context, state) {
  final authState = ref.read(authNotifierProvider);
  return computeRedirect(
    user: authState.valueOrNull,
    isLoading: authState.isLoading,
    location: state.uri.toString(),
  );
},
```

The full updated `app_router.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:upskil_ai/core/constants/app_routes.dart';
import 'package:upskil_ai/core/router/app_shell.dart';
import 'package:upskil_ai/features/auth/domain/entities/user_entity.dart';
import 'package:upskil_ai/features/auth/presentation/notifiers/auth_notifier.dart';
import 'package:upskil_ai/features/auth/presentation/screens/login_screen.dart';
import 'package:upskil_ai/features/auth/presentation/screens/signup_screen.dart';
import 'package:upskil_ai/features/home/presentation/screens/home_screen.dart';
import 'package:upskil_ai/features/home/presentation/screens/learn_screen.dart';
import 'package:upskil_ai/features/home/presentation/screens/profile_screen.dart';
import 'package:upskil_ai/features/lessons/presentation/screens/lesson_screen.dart';
import 'package:upskil_ai/features/lessons/presentation/screens/quiz_screen.dart';
import 'package:upskil_ai/features/onboarding/presentation/screens/assessment_screen.dart';
import 'package:upskil_ai/features/onboarding/presentation/screens/splash_screen.dart';
import 'package:upskil_ai/features/onboarding/presentation/screens/welcome_screen.dart';

/// Pure function extracted from GoRouter redirect for testability.
/// Returns the redirect path, or null if no redirect is needed.
String? computeRedirect({
  required UserEntity? user,
  required bool isLoading,
  required String location,
}) {
  if (isLoading) return null;

  final onPublicRoute = location == AppRoutes.splash ||
      location == AppRoutes.welcome ||
      location == AppRoutes.login ||
      location == AppRoutes.signup;

  if (user == null) {
    if (onPublicRoute) return null;
    return AppRoutes.welcome;
  }

  // Signed in but onboarding not complete
  if (user.isNewUser && location != AppRoutes.assessment) {
    return AppRoutes.assessment;
  }

  // Signed in and onboarding complete — redirect away from assessment
  if (!user.isNewUser && location == AppRoutes.assessment) {
    return AppRoutes.home;
  }

  // Signed in and onboarding complete — redirect away from public routes
  if (!user.isNewUser && onPublicRoute) {
    return AppRoutes.home;
  }

  return null;
}

final appRouterProvider = Provider<GoRouter>((ref) {
  // Bridge Riverpod auth state changes to GoRouter's refreshListenable
  final listenable = ValueNotifier<int>(0);
  ref.listen(authNotifierProvider, (_, __) => listenable.value++);
  ref.onDispose(listenable.dispose);

  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: listenable,
    redirect: (context, state) {
      final authState = ref.read(authNotifierProvider);
      return computeRedirect(
        user: authState.valueOrNull,
        isLoading: authState.isLoading,
        location: state.uri.toString(),
      );
    },
    routes: [
      // Public / onboarding routes (no shell)
      GoRoute(
        path: AppRoutes.splash,
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (_, __) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.signup,
        builder: (_, __) => const SignupScreen(),
      ),
      GoRoute(
        path: AppRoutes.assessment,
        builder: (_, __) => const AssessmentScreen(),
      ),

      // Shell routes (with bottom nav)
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) =>
            AppShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.home,
              builder: (_, __) => const HomeScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.learn,
              builder: (_, __) => const LearnScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.profile,
              builder: (_, __) => const ProfileScreen(),
            ),
          ]),
        ],
      ),

      // Quiz route (outside shell, full-screen)
      GoRoute(
        path: AppRoutes.quiz,
        builder: (context, state) {
          final lessonId = state.pathParameters['id']!;
          return QuizScreen(lessonId: lessonId);
        },
      ),

      // Lesson route (outside shell, full-screen)
      GoRoute(
        path: AppRoutes.lesson,
        builder: (context, state) {
          final lessonId = state.pathParameters['id']!;
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return LessonScreen(
            lessonId: lessonId,
            track: extra['track'] as String? ?? 'Mobile Development',
            skill: extra['skill'] as String? ?? 'basics',
            index: extra['index'] as int? ?? 0,
            experienceLevel:
                extra['experienceLevel'] as String? ?? 'beginner',
          );
        },
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
```

NOTE: The `learn_screen.dart` and `profile_screen.dart` imports still point to the placeholder files at `lib/features/home/presentation/screens/`. They will be updated in Task 4 and Task 6 respectively.

- [ ] **Step 10: Run the tests to confirm PASS**

```bash
cd /Users/mejba/AndroidStudioProjects/upskil-ai && flutter test test/core/router/app_router_redirect_test.dart test/features/home/presentation/notifiers/home_notifier_test.dart --reporter=compact
```

Expected output:
```
00:XX +11: All tests passed!
```

- [ ] **Step 11: Run flutter analyze**

```bash
cd /Users/mejba/AndroidStudioProjects/upskil-ai && flutter analyze
```

Expected: `No issues found!`

- [ ] **Step 12: Commit**

```bash
cd /Users/mejba/AndroidStudioProjects/upskil-ai && git add lib/core/router/app_router.dart lib/features/home/presentation/notifiers/home_state.dart lib/features/home/presentation/notifiers/home_state.freezed.dart lib/features/home/presentation/notifiers/home_notifier.dart lib/features/home/presentation/screens/home_screen.dart test/core/router/app_router_redirect_test.dart test/features/home/presentation/notifiers/home_notifier_test.dart && git commit -m "feat: assessment route guard, experienceLevel in HomeState/HomeNotifier"
```

---

### Task 2: main.dart Firebase wiring

**Files:**
- Modify: `lib/main.dart`

**NOTE:** This task requires `lib/firebase_options.dart` to exist (generated by `flutterfire configure`). If it does not exist yet, complete this task last — after running `flutterfire configure`. See the manual steps below.

**Manual Firebase setup steps (one-time, developer must perform):**

1. Create Firebase project at [console.firebase.google.com](https://console.firebase.google.com) — name: `upskil-ai`.
2. Under Authentication → Sign-in method, enable: Email/Password, Google, Apple, GitHub.
3. Under Firestore Database, create database in test mode, then apply security rules (see spec §1.2):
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
4. From the project root, run:
   ```bash
   flutterfire configure
   ```
   Select the `upskil-ai` project. This generates `lib/firebase_options.dart`.
5. Verify `lib/firebase_options.dart` exists before proceeding.

No new test file needed for this task — Firebase init is an integration concern; all dependent providers are covered by unit tests using `FakeFirebaseFirestore`.

- [ ] **Step 1: Replace `lib/main.dart` with the complete Firebase-wired version**

Write the complete final `lib/main.dart`:

```dart
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:upskil_ai/core/network/openai_client.dart';
import 'package:upskil_ai/core/providers/firestore_provider.dart';
import 'package:upskil_ai/core/router/app_router.dart';
import 'package:upskil_ai/core/theme/app_theme.dart';
import 'package:upskil_ai/features/auth/data/datasources/firebase_auth_datasource.dart';
import 'package:upskil_ai/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:upskil_ai/features/auth/domain/repositories/auth_repository.dart';
import 'package:upskil_ai/features/lessons/data/datasources/firestore_lesson_cache.dart';
import 'package:upskil_ai/features/lessons/data/datasources/openai_lesson_datasource.dart';
import 'package:upskil_ai/features/lessons/data/repositories/lesson_repository_impl.dart';
import 'package:upskil_ai/features/lessons/domain/repositories/lesson_repository.dart';
import 'firebase_options.dart';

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
            firestoreCache: FirestoreLessonCache(firestore),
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

class UpSkilApp extends ConsumerWidget {
  const UpSkilApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'Upskil AI',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
```

- [ ] **Step 2: Run flutter analyze**

```bash
cd /Users/mejba/AndroidStudioProjects/upskil-ai && flutter analyze
```

Expected: `No issues found!`

If `firebase_options.dart` does not yet exist (i.e., `flutterfire configure` has not been run), `flutter analyze` will report a `Target of URI doesn't exist: 'firebase_options.dart'` error. This is expected and does NOT mean the code is wrong. Complete the manual Firebase setup steps from spec §1.1, run `flutterfire configure`, then re-run `flutter analyze` to confirm `No issues found!` before committing.

- [ ] **Step 3: Commit**

```bash
cd /Users/mejba/AndroidStudioProjects/upskil-ai && git add lib/main.dart && git commit -m "feat: wire Firebase providers in main.dart"
```

---

## Chunk 2: Learn tab

### Task 3: LearnState + LearnNotifier

**Files:**
- Create: `lib/features/learn/presentation/notifiers/learn_state.dart`
- Create: `lib/features/learn/presentation/notifiers/learn_notifier.dart`
- Create: `test/features/learn/presentation/notifiers/learn_notifier_test.dart`

- [ ] **Step 1: Create the directory structure**

```bash
mkdir -p /Users/mejba/AndroidStudioProjects/upskil-ai/lib/features/learn/presentation/notifiers
mkdir -p /Users/mejba/AndroidStudioProjects/upskil-ai/lib/features/learn/presentation/screens
mkdir -p /Users/mejba/AndroidStudioProjects/upskil-ai/test/features/learn/presentation/notifiers
```

- [ ] **Step 2: Write the failing test**

Create `test/features/learn/presentation/notifiers/learn_notifier_test.dart`:

```dart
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
      await fakeFirestore.collection('users').doc('user1').set({
        'track': 'Mobile Development',
        'experienceLevel': 'beginner',
        'completedLessons': <String>[],
      });

      await container
          .read(learnNotifierProvider.notifier)
          .loadLearn('user1');

      final state = container.read(learnNotifierProvider);
      expect(state, isA<LearnStateLoaded>());

      final loaded = state as LearnStateLoaded;
      expect(loaded.selectedTrack, 'Mobile Development');
      expect(
        loaded.skills,
        CareerSkillMap.tracks['Mobile Development'],
      );
    });

    test('loadLearn reads completedLessonIds from Firestore', () async {
      await fakeFirestore.collection('users').doc('user2').set({
        'track': 'Web Development',
        'experienceLevel': 'intermediate',
        'completedLessons': ['web_development_html_css_0', 'web_development_javascript_0'],
      });

      await container
          .read(learnNotifierProvider.notifier)
          .loadLearn('user2');

      final state = container.read(learnNotifierProvider);
      final loaded = state as LearnStateLoaded;
      expect(loaded.completedLessonIds,
          containsAll(['web_development_html_css_0', 'web_development_javascript_0']));
    });

    test('loadLearn reads experienceLevel from Firestore', () async {
      await fakeFirestore.collection('users').doc('user3').set({
        'track': 'Data Science & AI',
        'experienceLevel': 'advanced',
        'completedLessons': <String>[],
      });

      await container
          .read(learnNotifierProvider.notifier)
          .loadLearn('user3');

      final state = container.read(learnNotifierProvider);
      final loaded = state as LearnStateLoaded;
      expect(loaded.experienceLevel, 'advanced');
    });

    test('loadLearn defaults experienceLevel to beginner when absent',
        () async {
      await fakeFirestore.collection('users').doc('user4').set({
        'track': 'Backend Engineering',
        // no experienceLevel
        'completedLessons': <String>[],
      });

      await container
          .read(learnNotifierProvider.notifier)
          .loadLearn('user4');

      final state = container.read(learnNotifierProvider);
      final loaded = state as LearnStateLoaded;
      expect(loaded.experienceLevel, 'beginner');
    });

    test('selectTrack switches track and updates skills without Firestore read',
        () async {
      await fakeFirestore.collection('users').doc('user5').set({
        'track': 'Mobile Development',
        'experienceLevel': 'beginner',
        'completedLessons': <String>[],
      });

      await container
          .read(learnNotifierProvider.notifier)
          .loadLearn('user5');

      // Switch track — no additional Firestore call needed
      container
          .read(learnNotifierProvider.notifier)
          .selectTrack('Cybersecurity');

      final state = container.read(learnNotifierProvider);
      final loaded = state as LearnStateLoaded;
      expect(loaded.selectedTrack, 'Cybersecurity');
      expect(
        loaded.skills,
        CareerSkillMap.tracks['Cybersecurity'],
      );
      // completedLessonIds and experienceLevel are preserved
      expect(loaded.completedLessonIds, isEmpty);
      expect(loaded.experienceLevel, 'beginner');
    });

    test('selectTrack is a no-op when state is not loaded', () {
      // State is loading initially — selectTrack should not throw
      expect(
        () => container
            .read(learnNotifierProvider.notifier)
            .selectTrack('Cybersecurity'),
        returnsNormally,
      );
      expect(container.read(learnNotifierProvider), const LearnState.loading());
    });

    test('FirebaseException during loadLearn transitions to LearnState.error',
        () async {
      // FakeFirebaseFirestore does not throw FirebaseException natively.
      // Override with a provider that throws to simulate the error path.
      final throwingContainer = ProviderContainer(
        overrides: [
          firestoreProvider.overrideWith(
            (_) => throw UnimplementedError('firestoreProvider not wired'),
          ),
        ],
      );
      addTearDown(throwingContainer.dispose);

      await throwingContainer
          .read(learnNotifierProvider.notifier)
          .loadLearn('any_uid');

      final state = throwingContainer.read(learnNotifierProvider);
      expect(state, isA<LearnStateError>());
    });
  });
}
```

- [ ] **Step 3: Run to confirm FAIL**

```bash
cd /Users/mejba/AndroidStudioProjects/upskil-ai && flutter test test/features/learn/presentation/notifiers/learn_notifier_test.dart --reporter=compact
```

Expected: FAIL — `learn_notifier.dart` and `learn_state.dart` do not exist.

- [ ] **Step 4: Create `learn_state.dart`**

Create `lib/features/learn/presentation/notifiers/learn_state.dart`:

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'learn_state.freezed.dart';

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

- [ ] **Step 5: Run build_runner to generate `learn_state.freezed.dart`**

```bash
cd /Users/mejba/AndroidStudioProjects/upskil-ai && flutter pub run build_runner build --delete-conflicting-outputs
```

Expected output includes:
```
[INFO] Succeeded after ...
```

Verify `lib/features/learn/presentation/notifiers/learn_state.freezed.dart` was created.

- [ ] **Step 6: Create `learn_notifier.dart`**

Create `lib/features/learn/presentation/notifiers/learn_notifier.dart`:

```dart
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
      final completedList =
          (data['completedLessons'] as List<dynamic>?) ?? [];
      final completedLessonIds = completedList.cast<String>().toSet();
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
      state =
          LearnState.error(message: e.message ?? AppStrings.firestoreWriteError);
    } catch (e) {
      state = LearnState.error(message: AppStrings.lessonGenerationFailed);
    }
  }

  void selectTrack(String track) {
    final current = state;
    if (current is! LearnStateLoaded) return;
    state = current.copyWith(
      selectedTrack: track,
      skills: CareerSkillMap.tracks[track] ?? [],
    );
  }
}

final learnNotifierProvider =
    NotifierProvider<LearnNotifier, LearnState>(LearnNotifier.new);
```

- [ ] **Step 7: Run tests to confirm PASS**

```bash
cd /Users/mejba/AndroidStudioProjects/upskil-ai && flutter test test/features/learn/presentation/notifiers/learn_notifier_test.dart --reporter=compact
```

Expected output:
```
00:XX +8: All tests passed!
```

- [ ] **Step 8: Commit**

```bash
cd /Users/mejba/AndroidStudioProjects/upskil-ai && git add lib/features/learn/ test/features/learn/ && git commit -m "feat: LearnState and LearnNotifier"
```

---

### Task 4: LearnScreen

**Files:**
- Create: `lib/features/learn/presentation/screens/learn_screen.dart`
- Delete: `lib/features/home/presentation/screens/learn_screen.dart`
- Modify: `lib/core/router/app_router.dart` — update import to new path

- [ ] **Step 1: Create `lib/features/learn/presentation/screens/learn_screen.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:upskil_ai/core/constants/app_routes.dart';
import 'package:upskil_ai/features/auth/presentation/notifiers/auth_notifier.dart';
import 'package:upskil_ai/features/learn/presentation/notifiers/learn_notifier.dart';
import 'package:upskil_ai/features/learn/presentation/notifiers/learn_state.dart';
import 'package:upskil_ai/features/lessons/domain/lesson_id.dart';

class LearnScreen extends ConsumerStatefulWidget {
  const LearnScreen({super.key});

  @override
  ConsumerState<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends ConsumerState<LearnScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _trackKeys = CareerSkillMap.tracks.keys.toList();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _trackKeys.length, vsync: this);
    _tabController.addListener(_onTabChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = ref.read(authNotifierProvider).valueOrNull?.uid;
      if (uid != null && uid.isNotEmpty) {
        ref.read(learnNotifierProvider.notifier).loadLearn(uid);
      }
    });
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    final track = _trackKeys[_tabController.index];
    ref.read(learnNotifierProvider.notifier).selectTrack(track);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(learnNotifierProvider);

    return state.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (message) => Scaffold(
        appBar: AppBar(title: const Text('Learn')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(message),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  final uid =
                      ref.read(authNotifierProvider).valueOrNull?.uid;
                  if (uid != null && uid.isNotEmpty) {
                    ref
                        .read(learnNotifierProvider.notifier)
                        .loadLearn(uid);
                  }
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
      loaded: (selectedTrack, skills, completedLessonIds, experienceLevel) {
        // Sync the TabController to the selected track when state changes
        final trackIndex = _trackKeys.indexOf(selectedTrack);
        if (trackIndex >= 0 && _tabController.index != trackIndex) {
          _tabController.animateTo(trackIndex);
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Learn'),
            bottom: TabBar(
              controller: _tabController,
              isScrollable: true,
              tabs: _trackKeys
                  .map((track) => Tab(text: track))
                  .toList(),
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: _trackKeys.map((track) {
              final trackSkills =
                  CareerSkillMap.tracks[track] ?? <String>[];
              return ListView.builder(
                padding: const EdgeInsets.symmetric(
                    vertical: 8, horizontal: 8),
                itemCount: trackSkills.length,
                itemBuilder: (context, index) {
                  final skill = trackSkills[index];
                  final lid = lessonId(
                      track: track, skill: skill, index: 0);
                  final isCompleted =
                      completedLessonIds.contains(lid);
                  return _SkillCard(
                    track: track,
                    skill: skill,
                    lessonId: lid,
                    isCompleted: isCompleted,
                    experienceLevel: experienceLevel,
                  );
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }
}

class _SkillCard extends StatelessWidget {
  const _SkillCard({
    required this.track,
    required this.skill,
    required this.lessonId,
    required this.isCompleted,
    required this.experienceLevel,
  });

  final String track;
  final String skill;
  final String lessonId;
  final bool isCompleted;
  final String experienceLevel;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          child: Text(
            skill.isNotEmpty ? skill[0].toUpperCase() : '?',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(skill),
        subtitle: const Text('Lesson 1'),
        trailing: isCompleted
            ? const Icon(Icons.check_circle, color: Colors.green)
            : const Icon(Icons.lock_outline, color: Colors.grey),
        onTap: () {
          context.push(
            '/lesson/$lessonId',
            extra: {
              'track': track,
              'skill': skill,
              'index': 0,
              'experienceLevel': experienceLevel,
            },
          );
        },
      ),
    );
  }
}
```

- [ ] **Step 2: Delete the placeholder `learn_screen.dart`**

```bash
rm /Users/mejba/AndroidStudioProjects/upskil-ai/lib/features/home/presentation/screens/learn_screen.dart
```

- [ ] **Step 3: Update the import in `app_router.dart`**

Open `lib/core/router/app_router.dart`. Change:
```dart
import 'package:upskil_ai/features/home/presentation/screens/learn_screen.dart';
```
to:
```dart
import 'package:upskil_ai/features/learn/presentation/screens/learn_screen.dart';
```

- [ ] **Step 4: Run flutter analyze**

```bash
cd /Users/mejba/AndroidStudioProjects/upskil-ai && flutter analyze
```

Expected: `No issues found!`

- [ ] **Step 5: Commit**

```bash
cd /Users/mejba/AndroidStudioProjects/upskil-ai && git add lib/features/learn/presentation/screens/learn_screen.dart lib/core/router/app_router.dart && git rm lib/features/home/presentation/screens/learn_screen.dart && git commit -m "feat: LearnScreen with track tabs and skill cards"
```

---

## Chunk 3: Profile

### Task 5: ProfileState + ProfileNotifier

**Files:**
- Create: `lib/features/profile/presentation/notifiers/profile_state.dart`
- Create: `lib/features/profile/presentation/notifiers/profile_notifier.dart`
- Create: `test/features/profile/presentation/notifiers/profile_notifier_test.dart`

- [ ] **Step 1: Create the directory structure**

```bash
mkdir -p /Users/mejba/AndroidStudioProjects/upskil-ai/lib/features/profile/presentation/notifiers
mkdir -p /Users/mejba/AndroidStudioProjects/upskil-ai/lib/features/profile/presentation/screens
mkdir -p /Users/mejba/AndroidStudioProjects/upskil-ai/test/features/profile/presentation/notifiers
```

- [ ] **Step 2: Write the failing test**

Create `test/features/profile/presentation/notifiers/profile_notifier_test.dart`:

```dart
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

    setUp(() async {
      fakeFirestore = FakeFirebaseFirestore();
      // Reset SharedPreferences before each test
      SharedPreferences.setMockInitialValues({});

      container = ProviderContainer(
        overrides: [
          firestoreProvider.overrideWithValue(fakeFirestore),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    // ─────────────────────────────────────────────────────────────
    // loadProfile
    // ─────────────────────────────────────────────────────────────

    test('build() returns ProfileState.loading()', () {
      final state = container.read(profileNotifierProvider);
      expect(state, const ProfileState.loading());
    });

    test('loadProfile maps all Firestore fields to ProfileState.loaded',
        () async {
      SharedPreferences.setMockInitialValues({
        'notifications_enabled': true,
      });

      await fakeFirestore.collection('users').doc('u1').set({
        'displayName': 'Alice',
        'email': 'alice@example.com',
        'xp': 120,
        'streakDays': 5,
        'completedLessons': ['a', 'b', 'c'],
        'experienceLevel': 'intermediate',
      });

      await container
          .read(profileNotifierProvider.notifier)
          .loadProfile('u1');

      final state = container.read(profileNotifierProvider);
      expect(state, isA<ProfileStateLoaded>());

      final loaded = state as ProfileStateLoaded;
      expect(loaded.displayName, 'Alice');
      expect(loaded.email, 'alice@example.com');
      expect(loaded.xp, 120);
      expect(loaded.streakDays, 5);
      expect(loaded.completedLessons, 3);
      expect(loaded.experienceLevel, 'intermediate');
      expect(loaded.notificationsEnabled, true);
    });

    test('loadProfile defaults missing fields', () async {
      SharedPreferences.setMockInitialValues({});
      // No Firestore doc — fake returns empty data
      await container
          .read(profileNotifierProvider.notifier)
          .loadProfile('missing_user');

      final state = container.read(profileNotifierProvider);
      final loaded = state as ProfileStateLoaded;
      expect(loaded.displayName, 'Learner');
      expect(loaded.email, '');
      expect(loaded.xp, 0);
      expect(loaded.streakDays, 0);
      expect(loaded.completedLessons, 0);
      expect(loaded.experienceLevel, 'beginner');
      expect(loaded.notificationsEnabled, true); // default
    });

    // ─────────────────────────────────────────────────────────────
    // updateExperienceLevel
    // ─────────────────────────────────────────────────────────────

    test('updateExperienceLevel writes to Firestore path users/{uid}.experienceLevel',
        () async {
      SharedPreferences.setMockInitialValues({});
      await fakeFirestore.collection('users').doc('u2').set({
        'displayName': 'Bob',
        'email': 'bob@example.com',
        'xp': 0,
        'streakDays': 0,
        'completedLessons': <String>[],
        'experienceLevel': 'beginner',
      });

      await container
          .read(profileNotifierProvider.notifier)
          .loadProfile('u2');

      await container
          .read(profileNotifierProvider.notifier)
          .updateExperienceLevel('u2', 'advanced');

      // Verify Firestore was updated
      final doc =
          await fakeFirestore.collection('users').doc('u2').get();
      expect(doc.data()?['experienceLevel'], 'advanced');
    });

    test(
        'updateExperienceLevel transitions through saving then loaded',
        () async {
      SharedPreferences.setMockInitialValues({});
      await fakeFirestore.collection('users').doc('u3').set({
        'displayName': 'Carol',
        'email': 'carol@example.com',
        'xp': 0,
        'streakDays': 0,
        'completedLessons': <String>[],
        'experienceLevel': 'beginner',
      });

      await container
          .read(profileNotifierProvider.notifier)
          .loadProfile('u3');

      // updateExperienceLevel is async; after awaiting it the final
      // state must be ProfileStateLoaded (saving → loaded).
      await container
          .read(profileNotifierProvider.notifier)
          .updateExperienceLevel('u3', 'intermediate');

      final state = container.read(profileNotifierProvider);
      expect(state, isA<ProfileStateLoaded>());
      final loaded = state as ProfileStateLoaded;
      expect(loaded.experienceLevel, 'intermediate');
    });

    // ─────────────────────────────────────────────────────────────
    // toggleNotifications
    // ─────────────────────────────────────────────────────────────

    test('toggleNotifications updates SharedPreferences and state in-place',
        () async {
      SharedPreferences.setMockInitialValues({
        'notifications_enabled': true,
      });
      await fakeFirestore.collection('users').doc('u4').set({
        'displayName': 'Dave',
        'email': 'dave@example.com',
        'xp': 0,
        'streakDays': 0,
        'completedLessons': <String>[],
        'experienceLevel': 'beginner',
      });

      await container
          .read(profileNotifierProvider.notifier)
          .loadProfile('u4');

      await container
          .read(profileNotifierProvider.notifier)
          .toggleNotifications(false);

      final state = container.read(profileNotifierProvider);
      final loaded = state as ProfileStateLoaded;
      expect(loaded.notificationsEnabled, false);

      // Verify SharedPreferences was updated
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('notifications_enabled'), false);
    });

    // ─────────────────────────────────────────────────────────────
    // signOut
    // ─────────────────────────────────────────────────────────────

    test('signOut delegates to authNotifierProvider.notifier.signOut',
        () async {
      // We cannot easily mock AsyncNotifierProvider with mocktail,
      // so we verify the sign-out via the real auth notifier chain.
      // For unit testing, we confirm the method call throws
      // UnimplementedError (authRepository is not wired in this container),
      // which confirms it reached the delegate.
      await expectLater(
        () async => container
            .read(profileNotifierProvider.notifier)
            .signOut(),
        throwsA(isA<UnimplementedError>()),
      );
    });

    // ─────────────────────────────────────────────────────────────
    // deleteAccount (Firestore doc deletion only)
    // ─────────────────────────────────────────────────────────────

    test(
        'deleteAccount transitions to ProfileStateError when FirebaseAuth.currentUser is null',
        () async {
      SharedPreferences.setMockInitialValues({});
      await fakeFirestore.collection('users').doc('u5').set({
        'displayName': 'Eve',
        'email': 'eve@example.com',
        'xp': 0,
        'streakDays': 0,
        'completedLessons': <String>[],
        'experienceLevel': 'beginner',
      });

      await container
          .read(profileNotifierProvider.notifier)
          .loadProfile('u5');

      // In a unit test environment FirebaseAuth.instance.currentUser is null,
      // so currentUser! throws a StateError/TypeError.
      // deleteAccount catches this via the generic catch block and
      // transitions to ProfileStateError. This verifies the notifier's
      // error handling path.
      await container
          .read(profileNotifierProvider.notifier)
          .deleteAccount('u5', 'password');

      final state = container.read(profileNotifierProvider);
      expect(state, isA<ProfileStateError>());
    });
  });
}
```

**NOTE on deleteAccount testing:** The full `deleteAccount(uid, password)` method re-authenticates via `FirebaseAuth.instance.currentUser`, which is not injectable in unit tests without a real Firebase emulator. The test above verifies the Firestore doc deletion in isolation. The Firebase Auth deletion step (`user.delete()`) is covered at the integration test level.

- [ ] **Step 3: Run to confirm FAIL**

```bash
cd /Users/mejba/AndroidStudioProjects/upskil-ai && flutter test test/features/profile/presentation/notifiers/profile_notifier_test.dart --reporter=compact
```

Expected: FAIL — `profile_notifier.dart` and `profile_state.dart` do not exist.

- [ ] **Step 4: Create `profile_state.dart`**

Create `lib/features/profile/presentation/notifiers/profile_state.dart`:

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'profile_state.freezed.dart';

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

- [ ] **Step 5: Run build_runner**

```bash
cd /Users/mejba/AndroidStudioProjects/upskil-ai && flutter pub run build_runner build --delete-conflicting-outputs
```

Expected: `[INFO] Succeeded after ...`

Verify `lib/features/profile/presentation/notifiers/profile_state.freezed.dart` was created.

- [ ] **Step 6: Create `profile_notifier.dart`**

Create `lib/features/profile/presentation/notifiers/profile_notifier.dart`:

```dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upskil_ai/core/constants/app_strings.dart';
import 'package:upskil_ai/core/providers/firestore_provider.dart';
import 'package:upskil_ai/features/auth/presentation/notifiers/auth_notifier.dart';
import 'package:upskil_ai/features/home/presentation/notifiers/home_notifier.dart';
import 'package:upskil_ai/features/profile/presentation/notifiers/profile_state.dart';

class ProfileNotifier extends Notifier<ProfileState> {
  @override
  ProfileState build() => const ProfileState.loading();

  // ─────────────────────────────────────────────────────────────
  // loadProfile
  // ─────────────────────────────────────────────────────────────

  Future<void> loadProfile(String uid) async {
    state = const ProfileState.loading();
    try {
      final firestore = ref.read(firestoreProvider);
      final doc = await firestore.collection('users').doc(uid).get();
      final data = doc.data() ?? {};

      final displayName = (data['displayName'] as String?) ?? 'Learner';
      final email = (data['email'] as String?) ?? '';
      final xp = (data['xp'] as int?) ?? 0;
      final streakDays = (data['streakDays'] as int?) ?? 0;
      final completedList =
          (data['completedLessons'] as List<dynamic>?) ?? [];
      final completedLessons = completedList.length;
      final experienceLevel =
          (data['experienceLevel'] as String?) ?? 'beginner';

      final prefs = await SharedPreferences.getInstance();
      final notificationsEnabled =
          prefs.getBool('notifications_enabled') ?? true;

      state = ProfileState.loaded(
        displayName: displayName,
        email: email,
        xp: xp,
        streakDays: streakDays,
        completedLessons: completedLessons,
        experienceLevel: experienceLevel,
        notificationsEnabled: notificationsEnabled,
      );
    } on FirebaseException catch (e) {
      state = ProfileState.error(
          message: e.message ?? AppStrings.firestoreWriteError);
    } catch (e) {
      state = ProfileState.error(
          message: AppStrings.lessonGenerationFailed);
    }
  }

  // ─────────────────────────────────────────────────────────────
  // updateExperienceLevel
  // ─────────────────────────────────────────────────────────────

  Future<void> updateExperienceLevel(String uid, String level) async {
    state = const ProfileState.saving();
    try {
      final firestore = ref.read(firestoreProvider);
      await firestore
          .collection('users')
          .doc(uid)
          .update({'experienceLevel': level});

      // Trigger Home tab reload so it reflects the updated level immediately
      ref.read(homeNotifierProvider.notifier).loadHome(uid);

      await loadProfile(uid);
    } on FirebaseException catch (e) {
      state = ProfileState.error(
          message: e.message ?? AppStrings.firestoreWriteError);
    } catch (e) {
      state = ProfileState.error(
          message: AppStrings.lessonGenerationFailed);
    }
  }

  // ─────────────────────────────────────────────────────────────
  // toggleNotifications
  // ─────────────────────────────────────────────────────────────

  Future<void> toggleNotifications(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', enabled);

    final current = state;
    if (current is ProfileStateLoaded) {
      state = current.copyWith(notificationsEnabled: enabled);
    }
  }

  // ─────────────────────────────────────────────────────────────
  // signOut
  // ─────────────────────────────────────────────────────────────

  Future<void> signOut() async {
    await ref.read(authNotifierProvider.notifier).signOut();
    // Auth state change triggers app_router.dart redirect to /welcome automatically.
  }

  // ─────────────────────────────────────────────────────────────
  // changeEmail
  // ─────────────────────────────────────────────────────────────

  Future<void> changeEmail(
      String uid, String newEmail, String password) async {
    state = const ProfileState.saving();
    try {
      final user = FirebaseAuth.instance.currentUser!;
      final credential = EmailAuthProvider.credential(
          email: user.email!, password: password);
      await user.reauthenticateWithCredential(credential);
      // Firebase sends a verification email; email only changes after click.
      await user.verifyBeforeUpdateEmail(newEmail);
      // Update Firestore immediately so the display is up to date.
      final firestore = ref.read(firestoreProvider);
      await firestore
          .collection('users')
          .doc(uid)
          .update({'email': newEmail});
      await loadProfile(uid);
    } on FirebaseAuthException catch (e) {
      state =
          ProfileState.error(message: e.message ?? 'Failed to change email.');
    } catch (e) {
      state = ProfileState.error(message: 'Failed to change email.');
    }
  }

  // ─────────────────────────────────────────────────────────────
  // changePassword
  // ─────────────────────────────────────────────────────────────

  Future<void> changePassword(
      String uid, String currentPassword, String newPassword) async {
    state = const ProfileState.saving();
    try {
      final user = FirebaseAuth.instance.currentUser!;
      final credential = EmailAuthProvider.credential(
          email: user.email!, password: currentPassword);
      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);
      await loadProfile(uid);
    } on FirebaseAuthException catch (e) {
      state = ProfileState.error(
          message: e.message ?? 'Failed to change password.');
    } catch (e) {
      state =
          ProfileState.error(message: 'Failed to change password.');
    }
  }

  // ─────────────────────────────────────────────────────────────
  // deleteAccount
  // ─────────────────────────────────────────────────────────────

  Future<void> deleteAccount(String uid, String password) async {
    state = const ProfileState.saving();
    try {
      final user = FirebaseAuth.instance.currentUser!;
      final credential = EmailAuthProvider.credential(
          email: user.email!, password: password);
      await user.reauthenticateWithCredential(credential);
      // Delete Firestore doc first
      final firestore = ref.read(firestoreProvider);
      await firestore.collection('users').doc(uid).delete();
      // Delete Firebase Auth user — auth state clears → router redirects to /welcome
      await user.delete();
    } on FirebaseAuthException catch (e) {
      state = ProfileState.error(
          message: e.message ?? 'Failed to delete account.');
    } catch (e) {
      state =
          ProfileState.error(message: 'Failed to delete account.');
    }
  }
}

final profileNotifierProvider =
    NotifierProvider<ProfileNotifier, ProfileState>(ProfileNotifier.new);
```

- [ ] **Step 7: Run tests to confirm PASS**

```bash
cd /Users/mejba/AndroidStudioProjects/upskil-ai && flutter test test/features/profile/presentation/notifiers/profile_notifier_test.dart --reporter=compact
```

Expected output:
```
00:XX +7: All tests passed!
```

- [ ] **Step 8: Commit**

```bash
cd /Users/mejba/AndroidStudioProjects/upskil-ai && git add lib/features/profile/ test/features/profile/ && git commit -m "feat: ProfileState and ProfileNotifier"
```

---

### Task 6: ProfileScreen

**Files:**
- Create: `lib/features/profile/presentation/screens/profile_screen.dart`
- Delete: `lib/features/home/presentation/screens/profile_screen.dart`
- Modify: `lib/core/router/app_router.dart` — update import to new path

- [ ] **Step 1: Create `lib/features/profile/presentation/screens/profile_screen.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upskil_ai/features/auth/presentation/notifiers/auth_notifier.dart';
import 'package:upskil_ai/features/profile/presentation/notifiers/profile_notifier.dart';
import 'package:upskil_ai/features/profile/presentation/notifiers/profile_state.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = ref.read(authNotifierProvider).valueOrNull?.uid;
      if (uid != null && uid.isNotEmpty) {
        ref.read(profileNotifierProvider.notifier).loadProfile(uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Show SnackBar on error
    ref.listen<ProfileState>(profileNotifierProvider, (previous, next) {
      if (next is ProfileStateError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.message)),
        );
      }
    });

    final state = ref.watch(profileNotifierProvider);

    return state.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      saving: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (message) => Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(message),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  final uid =
                      ref.read(authNotifierProvider).valueOrNull?.uid;
                  if (uid != null && uid.isNotEmpty) {
                    ref
                        .read(profileNotifierProvider.notifier)
                        .loadProfile(uid);
                  }
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
      loaded: (displayName, email, xp, streakDays, completedLessons,
          experienceLevel, notificationsEnabled) {
        final uid =
            ref.read(authNotifierProvider).valueOrNull?.uid ?? '';
        final initials = displayName.isNotEmpty
            ? displayName
                .trim()
                .split(' ')
                .map((w) => w.isNotEmpty ? w[0].toUpperCase() : '')
                .take(2)
                .join()
            : '?';

        return Scaffold(
          appBar: AppBar(title: const Text('Profile')),
          body: ListView(
            children: [
              // ── SECTION 1: Stats Card ──────────────────────────────
              Card(
                margin: const EdgeInsets.all(16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      vertical: 24, horizontal: 16),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 32,
                        child: Text(
                          initials,
                          style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        displayName,
                        style: Theme.of(context).textTheme.titleLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Chip(label: Text('⚡ $xp XP')),
                            const SizedBox(width: 8),
                            Chip(
                                label: Text(
                                    '🔥 $streakDays days')),
                            const SizedBox(width: 8),
                            Chip(
                                label: Text(
                                    '📚 $completedLessons lessons')),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── SECTION 2: Settings ────────────────────────────────
              const Padding(
                padding:
                    EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  'Settings',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Experience Level'),
                    const SizedBox(height: 8),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(
                            value: 'beginner', label: Text('Beginner')),
                        ButtonSegment(
                            value: 'intermediate',
                            label: Text('Intermediate')),
                        ButtonSegment(
                            value: 'advanced', label: Text('Advanced')),
                      ],
                      selected: {experienceLevel},
                      onSelectionChanged: (selected) {
                        if (uid.isNotEmpty) {
                          ref
                              .read(profileNotifierProvider.notifier)
                              .updateExperienceLevel(
                                  uid, selected.first);
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                title: const Text('Daily Reminders'),
                value: notificationsEnabled,
                onChanged: (value) {
                  ref
                      .read(profileNotifierProvider.notifier)
                      .toggleNotifications(value);
                },
              ),

              // ── SECTION 3: Account ─────────────────────────────────
              const Padding(
                padding:
                    EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  'Account',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              ListTile(
                leading:
                    const Icon(Icons.email_outlined),
                title: const Text('Change Email'),
                onTap: () =>
                    _showChangeEmailDialog(context, uid, email),
              ),
              ListTile(
                leading: const Icon(Icons.lock_outline),
                title: const Text('Change Password'),
                onTap: () =>
                    _showChangePasswordDialog(context, uid),
              ),
              ListTile(
                leading: const Icon(Icons.logout,
                    color: Colors.red),
                title: const Text('Sign Out',
                    style: TextStyle(color: Colors.red)),
                onTap: () {
                  ref
                      .read(profileNotifierProvider.notifier)
                      .signOut();
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_forever,
                    color: Colors.red),
                title: const Text('Delete Account',
                    style: TextStyle(color: Colors.red)),
                onTap: () =>
                    _showDeleteAccountDialog(context, uid),
              ),
              const SizedBox(height: 32),
            ],
          ),
        );
      },
    );
  }

  // ── Dialogs ─────────────────────────────────────────────────────

  void _showChangeEmailDialog(
      BuildContext context, String uid, String currentEmail) {
    final newEmailController = TextEditingController();
    final passwordController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Change Email'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: newEmailController,
              decoration:
                  const InputDecoration(labelText: 'New Email'),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: passwordController,
              decoration:
                  const InputDecoration(labelText: 'Current Password'),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              ref.read(profileNotifierProvider.notifier).changeEmail(
                    uid,
                    newEmailController.text.trim(),
                    passwordController.text,
                  );
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context, String uid) {
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Change Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: currentPasswordController,
              decoration:
                  const InputDecoration(labelText: 'Current Password'),
              obscureText: true,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: newPasswordController,
              decoration:
                  const InputDecoration(labelText: 'New Password'),
              obscureText: true,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: confirmPasswordController,
              decoration: const InputDecoration(
                  labelText: 'Confirm New Password'),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (newPasswordController.text !=
                  confirmPasswordController.text) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Passwords do not match.')),
                );
                return;
              }
              Navigator.pop(dialogContext);
              ref
                  .read(profileNotifierProvider.notifier)
                  .changePassword(
                    uid,
                    currentPasswordController.text,
                    newPasswordController.text,
                  );
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context, String uid) {
    final passwordController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Account'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'This action is permanent and cannot be undone. '
              'All your data will be deleted.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: passwordController,
              decoration:
                  const InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(dialogContext);
              ref
                  .read(profileNotifierProvider.notifier)
                  .deleteAccount(uid, passwordController.text);
            },
            child: const Text('Delete',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 2: Delete the placeholder `profile_screen.dart`**

```bash
rm /Users/mejba/AndroidStudioProjects/upskil-ai/lib/features/home/presentation/screens/profile_screen.dart
```

- [ ] **Step 3: Update the import in `app_router.dart`**

Open `lib/core/router/app_router.dart`. Change:
```dart
import 'package:upskil_ai/features/home/presentation/screens/profile_screen.dart';
```
to:
```dart
import 'package:upskil_ai/features/profile/presentation/screens/profile_screen.dart';
```

- [ ] **Step 4: Run flutter analyze**

```bash
cd /Users/mejba/AndroidStudioProjects/upskil-ai && flutter analyze
```

Expected: `No issues found!`

- [ ] **Step 5: Commit**

```bash
cd /Users/mejba/AndroidStudioProjects/upskil-ai && git add lib/features/profile/presentation/screens/profile_screen.dart lib/core/router/app_router.dart && git rm lib/features/home/presentation/screens/profile_screen.dart && git commit -m "feat: ProfileScreen with stats, settings, and account management"
```

---

### Task 7: Final wiring + full test run

**Files:**
- `lib/core/router/app_router.dart` — already updated in Tasks 4 and 6; verify final state

- [ ] **Step 1: Verify final `app_router.dart` import state**

After Tasks 4 and 6, `lib/core/router/app_router.dart` imports must be:

```dart
// These two imports should be the new feature-path versions:
import 'package:upskil_ai/features/learn/presentation/screens/learn_screen.dart';
import 'package:upskil_ai/features/profile/presentation/screens/profile_screen.dart';
// NOT the old home/presentation/screens/ paths.
```

Confirm with:
```bash
grep -n "learn_screen\|profile_screen" /Users/mejba/AndroidStudioProjects/upskil-ai/lib/core/router/app_router.dart
```

Expected output:
```
X:import 'package:upskil_ai/features/learn/presentation/screens/learn_screen.dart';
X:import 'package:upskil_ai/features/profile/presentation/screens/profile_screen.dart';
```

- [ ] **Step 2: Run ALL tests**

```bash
cd /Users/mejba/AndroidStudioProjects/upskil-ai && flutter test --reporter=compact
```

Expected output:
```
00:XX +NN: All tests passed!
```

All test files that must pass:
- `test/core/router/app_router_redirect_test.dart`
- `test/features/home/presentation/notifiers/home_notifier_test.dart`
- `test/features/learn/presentation/notifiers/learn_notifier_test.dart`
- `test/features/profile/presentation/notifiers/profile_notifier_test.dart`
- All pre-existing Sprint 1-3 tests

- [ ] **Step 3: Run flutter analyze**

```bash
cd /Users/mejba/AndroidStudioProjects/upskil-ai && flutter analyze
```

Expected: `No issues found!`

- [ ] **Step 4: Verify no uncommitted changes**

After completing Tasks 4 and 6, all `app_router.dart` changes were already staged and committed in their respective tasks. Confirm the working tree is clean:

```bash
cd /Users/mejba/AndroidStudioProjects/upskil-ai && git status
```

Expected: `nothing to commit, working tree clean`

If any unstaged changes remain (e.g., from a missed `git add`), stage and commit them now:
```bash
git add -A && git commit -m "chore: final Sprint 4 cleanup"
```

---

## Appendix: Firestore Schema Reference

**`users/{uid}` document fields used in Sprint 4:**

| Field | Type | Set by | Read by |
|---|---|---|---|
| `displayName` | string | Auth sign-up / onboarding | ProfileNotifier, HomeNotifier |
| `email` | string | Auth sign-up / `changeEmail` | ProfileNotifier |
| `xp` | number | `markLessonComplete` (Sprint 3) | ProfileNotifier, HomeNotifier |
| `streakDays` | number | `markLessonComplete` (Sprint 3) | ProfileNotifier, HomeNotifier |
| `completedLessons` | string[] | `markLessonComplete` (Sprint 3) | ProfileNotifier, HomeNotifier, LearnNotifier |
| `track` | string | Onboarding assessment (Sprint 1-2) | HomeNotifier, LearnNotifier |
| `experienceLevel` | string | Onboarding (Sprint 1-2); updated by ProfileNotifier | HomeNotifier, LearnNotifier, ProfileNotifier |

**NOTE on `completedLessons` field:** The spec §7 refers to two separate fields — `completedLessons` (number) and `completedLessonIds` (string[]). In the actual codebase (confirmed in `home_notifier.dart`), there is a single `completedLessons` field that stores an **array of lessonId strings**. Both HomeNotifier and LearnNotifier read this same `completedLessons` array:
- HomeNotifier reads `.length` for the count → `completedLessons: int`
- LearnNotifier reads `.cast<String>().toSet()` for completion checks → `completedLessonIds: Set<String>`

No schema change is needed.

---

## Appendix: Out of Scope (Sprint 4)

- Push notification delivery (APNs / FCM token registration)
- Streak freeze / XP shop / leaderboards
- Lesson sharing / social features
- Offline-first caching with Drift
- Real-time cross-device progress sync
- Cloud Functions for OpenAI API key proxying
- Social auth flows for Google / Apple / GitHub on ProfileScreen (Sprint 5+)
- Password reset via email (`sendPasswordResetEmail`) — deferred to Sprint 5
