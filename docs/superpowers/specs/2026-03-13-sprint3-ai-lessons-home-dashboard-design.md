# Upskil AI — Sprint 3: AI Lesson Engine + Home Dashboard Design Spec

**Date:** 2026-03-13
**Author:** Engr. Mejba Ahmed
**Status:** Approved
**Scope:** Phase 1, Sprint 3 (Weeks 5-6) — AI-Generated Lessons + Real Home Dashboard

---

## 1. Overview

Sprint 3 replaces the placeholder Home screen with a real Dashboard and introduces the AI Lesson Engine: a Clean Architecture feature that generates rich lesson content via OpenAI GPT-4o-mini, caches results in Firestore, and presents them in a full lesson viewer and quiz screen.

**Deliverables:**
- `lessons/` feature module (domain + data + presentation)
- Real `home/` screen replacing the Sprint 1-2 placeholder
- `ShellRoute` + `BottomNavigationBar` with Home / Learn / Profile tabs
- Lesson viewer screen with rich content sections
- 5-question multiple-choice quiz screen with XP/unlock system
- Direct Dio → OpenAI integration with Firestore cache-first strategy
- TDD throughout: unit tests for all layers, widget tests for screens

---

## 2. Architecture

### 2.1 New Feature Modules

```
lib/features/
├── lessons/
│   ├── domain/
│   │   ├── entities/lesson_entity.dart           # Freezed immutable lesson
│   │   ├── entities/quiz_question_entity.dart     # Freezed quiz question
│   │   └── repositories/lesson_repository.dart   # abstract interface
│   ├── data/
│   │   ├── datasources/openai_lesson_datasource.dart   # Dio → OpenAI chat completions
│   │   ├── datasources/firestore_lesson_cache.dart     # Firestore read/write cache
│   │   ├── models/lesson_model.dart                    # JSON DTO with toEntity()
│   │   └── repositories/lesson_repository_impl.dart    # cache-first orchestration
│   └── presentation/
│       ├── notifiers/lesson_notifier.dart         # AsyncNotifierProvider<LessonEntity>
│       ├── screens/lesson_screen.dart             # rich lesson viewer
│       └── screens/quiz_screen.dart               # 5-question quiz
└── home/
    └── presentation/
        ├── notifiers/home_notifier.dart           # AsyncNotifier<HomeState>
        └── screens/home_screen.dart               # replaces placeholder
```

### 2.2 New Core Files

```
lib/core/
└── network/
    └── openai_client.dart    # singleton Dio instance (see §4.6 for full spec)
lib/core/constants/
    └── app_durations.dart    # named duration constants (AppDurations.kQuizAutoAdvance, etc.)
```

### 2.3 Updated Files

- `lib/core/constants/app_routes.dart` — add `/lesson/:id`, `/quiz/:id`, `/learn`, `/profile`
- `lib/core/error/failures.dart` — add `RateLimitFailure`
- `lib/features/home/presentation/screens/home_screen.dart` — full rebuild
- `lib/core/router/app_router.dart` — migrate Home/Learn/Profile into `ShellRoute`

---

## 3. Domain Layer

### 3.1 LessonEntity (Freezed)

```dart
@freezed
class LessonEntity with _$LessonEntity {
  const factory LessonEntity({
    required String id,              // deterministic: see §4.1
    required String title,
    required String summary,         // 3 paragraphs
    required List<String> keyConcepts,   // 5-7 items
    required String codeExample,     // empty string if not applicable
    required String projectTask,
    required List<QuizQuestionEntity> quiz,  // exactly 5 questions (enforced at repo layer)
    required int readTimeMin,
    @Default(false) bool isCompleted,
  }) = _LessonEntity;
}
```

### 3.2 QuizQuestionEntity (Freezed)

```dart
@freezed
class QuizQuestionEntity with _$QuizQuestionEntity {
  const factory QuizQuestionEntity({
    required String question,
    required List<String> options,    // exactly 4 options
    required int answerIndex,         // 0-3
  }) = _QuizQuestionEntity;
}
```

### 3.3 LessonRepository Interface

```dart
abstract interface class LessonRepository {
  /// Returns cached or AI-generated lesson.
  /// Enforces quiz.length == 5 — retries generation if AI returns fewer.
  Future<(LessonEntity?, Failure?)> getLesson({
    required String uid,
    required String track,
    required String skill,
    required int lessonIndex,
    required String experienceLevel,
  });

  /// Marks lesson complete, increments XP atomically.
  Future<Failure?> markLessonComplete({
    required String uid,
    required String lessonId,
    required int xpEarned,    // always 10 in Sprint 3
  });
}
```

### 3.4 Provider Registration

Following the Sprint 1-2 `authRepositoryProvider` pattern — throws at construction and is overridden externally:

```dart
// lib/features/lessons/domain/repositories/lesson_repository.dart
final lessonRepositoryProvider = Provider<LessonRepository>(
  (_) => throw UnimplementedError('lessonRepositoryProvider not wired'),
);
```

Overridden in `main.dart`:
```dart
lessonRepositoryProvider.overrideWithValue(
  LessonRepositoryImpl(
    openaiDatasource: OpenAILessonDatasource(openaiClient),
    firestoreCache: FirestoreLessonCache(FirebaseFirestore.instance),
  ),
),
```

Overridden in all test `ProviderContainer`s with mock implementations.

### 3.5 Failure Sealed Class Extension

Add to `lib/core/error/failures.dart`:

```dart
final class RateLimitFailure extends Failure {
  const RateLimitFailure([super.message = 'Too many requests. Please try again in a moment.']);
}
```

---

## 4. Data Layer

### 4.1 Lesson ID Convention

Deterministic ID prevents duplicate generation. Tested separately (see §7):

```dart
String lessonId({
  required String track,
  required String skill,
  required int index,
}) =>
    '${track}_${skill}_$index'
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9_]'), '_')  // handles "iOS (Swift)", slashes, spaces
        .replaceAll(RegExp(r'_+'), '_');           // collapse multiple underscores
// "Mobile Development" + "iOS (Swift)" + 0 → "mobile_development_ios_swift_0"
```

### 4.2 Cache-First Repository Logic

```
LessonRepositoryImpl.getLesson(uid, track, skill, lessonIndex, experienceLevel)
  ↓
1. firestoreLessonCache.get(uid, lessonId(track, skill, lessonIndex))
   → HIT:  LessonModel.toEntity() → validate quiz.length == 5 → return
   → MISS: continue ↓
  ↓
2. openaiLessonDatasource.generate(track, skill, lessonIndex, experienceLevel)
   → FAILURE (network/rate/server): return (null, failure)
   → SUCCESS: validate quiz.length == 5
       → INVALID: retry once with stricter prompt
           → STILL INVALID: return (null, ServerFailure('Invalid lesson format'))
       → VALID: continue ↓
  ↓
3. firestoreLessonCache.save(uid, lessonId, lessonModel)
   → write failure: log only, do NOT block lesson return
  ↓
4. return (lessonModel.toEntity(), null)
```

Firestore path: `users/{uid}/lessons/{lessonId}`

### 4.3 OpenAI Prompt (exact template)

```
System message:
"You are a technical education content generator.
Respond with ONLY valid JSON. No markdown fences, no explanation, no text outside the JSON object."

User message:
"Generate a programming lesson as a JSON object with exactly these fields:
{
  \"title\": \"<string>\",
  \"summary\": \"<string — 3 paragraphs separated by \\n\\n>\",
  \"keyConcepts\": [\"<string>\", ...],   // 5 to 7 items
  \"codeExample\": \"<string or empty string if not applicable>\",
  \"projectTask\": \"<string — one hands-on task>\",
  \"quiz\": [
    {
      \"question\": \"<string>\",
      \"options\": [\"<a>\", \"<b>\", \"<c>\", \"<d>\"],   // exactly 4
      \"answerIndex\": <0|1|2|3>
    }
  ],   // exactly 5 items
  \"readTimeMin\": <integer>
}

Topic: {skill} — Lesson {lessonIndex + 1}
Career track: {track}
Experience level: {experienceLevel}
Keep content practical and suitable for a {experienceLevel} learner."
```

**Validation after parse:**
- `quiz.length` must equal 5; each `options.length` must equal 4; each `answerIndex` must be 0–3
- On validation failure: retry once with the same prompt before returning `ServerFailure`

### 4.4 Error Handling

| Scenario | Result |
|---|---|
| OpenAI 429 (rate limit) | `dio_smart_retry` retries up to 2×, then `RateLimitFailure` |
| OpenAI 500 | `ServerFailure('Lesson generation failed. Please try again.')` |
| Malformed / invalid JSON | Retry once, then `ServerFailure('Invalid lesson format.')` |
| quiz.length != 5 after parse | Retry once, then `ServerFailure('Invalid lesson format.')` |
| No internet | `NetworkFailure('No internet connection.')` |
| Firestore write failure | Log only — lesson still returned to UI |

All error message strings are constants in `lib/core/constants/app_strings.dart` (new file).

### 4.5 New Dependencies

```yaml
# pubspec.yaml additions
dependencies:
  dio: ^5.7.0
  dio_smart_retry: ^6.0.0

dev_dependencies:
  pretty_dio_logger: ^1.4.0    # dev-only, gated behind kDebugMode in openai_client.dart
  http_mock_adapter: ^0.6.1    # Dio mocking in tests
```

**API key injection (never hardcoded):**
```bash
flutter run --dart-define=OPENAI_API_KEY=sk-...
flutter build apk --dart-define=OPENAI_API_KEY=sk-...
```

Local reference (git-ignored):
```
# .env  (add to .gitignore)
OPENAI_API_KEY=sk-...
```

### 4.6 OpenAI Client Specification

`lib/core/network/openai_client.dart` — singleton `Dio` instance, injected into datasources:

```dart
Dio buildOpenAIClient() {
  final dio = Dio(BaseOptions(
    baseUrl: 'https://api.openai.com/v1/',
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 30),
    headers: {
      'Authorization': 'Bearer ${const String.fromEnvironment('OPENAI_API_KEY')}',
      'Content-Type': 'application/json',
    },
  ));

  dio.interceptors.add(RetryInterceptor(
    dio: dio,
    retries: 2,
    retryableExtraStatuses: {429},
  ));

  if (kDebugMode) {
    dio.interceptors.add(PrettyDioLogger());
  }

  return dio;
}

// buildOpenAIClient() is a standalone factory — used inside main.dart override only.
final openAIClientProvider = Provider<Dio>(
  (_) => throw UnimplementedError('openAIClientProvider not wired'),
);
```

`openAIClientProvider` follows the Sprint 1-2 provider pattern: throws `UnimplementedError` at construction and is overridden externally in `main.dart` with `buildOpenAIClient()` and in all test `ProviderContainer`s with a mock `Dio` instance via `http_mock_adapter`.

---

## 5. Presentation Layer

### 5.1 HomeState

```dart
@freezed
class HomeState with _$HomeState {
  const factory HomeState({
    required UserEntity user,
    required String dailyLessonId,
    required String dailySkill,
    required List<String> recommendedLessonIds,   // next 5 unread, ordered
    @Default(0) int lessonsCompleted,
    @Default(0) int streakDays,
    @Default(0) int xp,
  }) = _HomeState;
}
```

### 5.2 HomeNotifier (AsyncNotifier)

```dart
class HomeNotifier extends AsyncNotifier<HomeState> {
  @override
  Future<HomeState> build() async {
    final user = ref.watch(authNotifierProvider).requireValue!;
    // Read progress fields from Firestore users/{uid}
    final doc = await FirebaseFirestore.instance
        .collection('users').doc(user.uid).get();
    final data = doc.data() ?? {};

    final dayIndex = DateTime.now().difference(DateTime(2026, 1, 1)).inDays;
    final skills = user.selectedSkills;
    final dailySkill = skills[dayIndex % skills.length];
    final dailyLessonIndex = dayIndex ~/ skills.length;
    final dailyLessonId = lessonId(
      track: user.selectedCareerTrack ?? '',
      skill: dailySkill,
      index: dailyLessonIndex,
    );

    // Recommendations: next 5 lesson IDs not in completedLessonIds, in round-robin skill order
    final completed = List<String>.from(data['completedLessonIds'] ?? []);
    final recommendations = _buildRecommendations(
      skills: skills,
      track: user.selectedCareerTrack ?? '',
      completed: completed,
      count: 5,
      startDayIndex: dayIndex + 1,   // start from tomorrow's slot
    );

    return HomeState(
      user: user,
      dailyLessonId: dailyLessonId,
      dailySkill: dailySkill,
      recommendedLessonIds: recommendations,
      lessonsCompleted: (data['lessonsCompleted'] as int?) ?? 0,
      streakDays: (data['streakDays'] as int?) ?? 0,
      xp: (data['xp'] as int?) ?? 0,
    );
  }
}
```

**Recommendation algorithm:**
Starting from `startDayIndex`, iterate `dayIndex++` advancing through the round-robin skill/lessonIndex schedule. Skip any `lessonId` present in `completedLessonIds`. Collect the first 5 unique unread IDs. This is deterministic, testable, and requires no Firestore reads.

### 5.3 Home Screen Layout

```
AppBar: "Good morning, {firstName}"       [🔔]
──────────────────────────────────────────────
TODAY'S LESSON card (full-width, elevated)
  Career track chip  •  Skill chip
  Lesson title (2 lines max, or loading skeleton)
  ⏱ {readTimeMin} min  ████████░░ progress bar
  [ Start Lesson ]  (ElevatedButton)
──────────────────────────────────────────────
Your Progress  (row)
  📚 {lessonsCompleted} lessons
  🔥 {streakDays}-day streak
  Skill progress: ████████░░ {lessonsCompleted}/{totalLessons}
──────────────────────────────────────────────
Recommended for You  (horizontal scroll)
  LessonCard × 5  (tap → /lesson/:id)
──────────────────────────────────────────────
BottomNavigationBar: Home | Learn | Profile
```

`AsyncValue` pattern: `HomeState` loading → show skeleton cards; error → inline retry banner.

### 5.4 LessonScreen

Scrollable single screen with sections rendered in order:
1. **Header** — title, track/skill chips, read time, completion badge (if `isCompleted`)
2. **Summary** — `Text` body (3 paragraphs)
3. **Key Concepts** — `Wrap` of outlined `Chip` widgets
4. **Code Example** — dark `Container` with monospace `SelectableText`; omitted if `codeExample.isEmpty`
5. **Project Task** — `Card` with task description
6. **Take Quiz** button → `context.push('/quiz/$lessonId')`

`AsyncValue` pattern: skeleton shimmer while loading; error banner + retry button on failure.

### 5.5 QuizScreen

- `PageView` with `NeverScrollableScrollPhysics` (user cannot swipe back)
- Per-question UI: question text, 4 answer `ListTile` options
- On tap: highlight correct answer green, wrong answer red; disable all options
- Auto-advance after `AppDurations.kQuizAutoAdvance` (1200ms, defined in `app_durations.dart`)
- Pass threshold: `score / quiz.length >= 0.6` (60% — handles any future length variation)
- **Pass screen:** "🎉 Well done! +10 XP" → calls `markLessonComplete` → navigates back to Home
- **Fail screen:** "Almost! Review and try again" → restart from question 0

### 5.6 GoRouter Shell Route Migration

`app_router.dart` is refactored to use `ShellRoute` for the three main tabs:

```dart
ShellRoute(
  builder: (context, state, child) => AppShell(child: child),
  routes: [
    GoRoute(path: AppRoutes.home, builder: (_, __) => const HomeScreen()),
    GoRoute(path: AppRoutes.learn, builder: (_, __) => const LearnScreen()),
    GoRoute(path: AppRoutes.profile, builder: (_, __) => const ProfileScreen()),
  ],
),
GoRoute(
  path: '/lesson/:id',
  builder: (context, state) => LessonScreen(lessonId: state.pathParameters['id']!),
),
GoRoute(
  path: '/quiz/:id',
  builder: (context, state) => QuizScreen(lessonId: state.pathParameters['id']!),
),
```

`AppShell` is a `ConsumerWidget` that renders the `BottomNavigationBar` and `child` — the active tab body.

The existing `/home` `GoRoute` is removed and replaced by the shell. Auth redirect logic in the `redirect` callback is unchanged.

---

## 6. Firestore Schema Extensions

**Atomic writes mandatory** for numeric fields:

```dart
// On markLessonComplete:
await FirebaseFirestore.instance.collection('users').doc(uid).update({
  'lessonsCompleted': FieldValue.increment(1),
  'xp':              FieldValue.increment(xpEarned),  // always 10 in Sprint 3
  'lastLessonDate':  FieldValue.serverTimestamp(),
  'completedLessonIds': FieldValue.arrayUnion([lessonId]),
  // streakDays updated via Cloud Function or client-side streak logic (see below)
});
```

**Streak calculation (client-side, Sprint 3):**
```dart
// Read lastLessonDate from Firestore before update
// If lastLessonDate == yesterday: increment streakDays
// If lastLessonDate == today: no change (already completed today)
// Otherwise: reset streakDays to 1
await doc.update({'streakDays': FieldValue.increment(newStreakDelta)});
```

**Subcollection: lessons cache**

```
users/{uid}/lessons/{lessonId}:
  title: string
  summary: string
  keyConcepts: string[]
  codeExample: string
  projectTask: string
  quiz: map[]           // [{question, options[], answerIndex}]
  readTimeMin: number
  isCompleted: boolean
  generatedAt: Timestamp
```

---

## 7. Testing Strategy

All new code is TDD — write failing test first, implement, verify pass, commit.

| Test file | What it covers |
|---|---|
| `test/features/lessons/domain/lesson_entity_test.dart` | Default values, `isCompleted` defaults false |
| `test/features/lessons/domain/lesson_id_test.dart` | Deterministic ID; `iOS (Swift)` → `ios_swift`; spaces/slashes; collision-free across tracks |
| `test/features/lessons/data/lesson_model_test.dart` | `fromJson` round-trip; `toEntity()` mapping; quiz.length != 5 triggers parse error |
| `test/features/lessons/data/openai_lesson_datasource_test.dart` | Valid JSON → model; malformed JSON → retry once → ServerFailure; 429 → RateLimitFailure; 500 → ServerFailure; timeout → NetworkFailure |
| `test/features/lessons/data/firestore_lesson_cache_test.dart` | Cache hit returns model; cache miss returns null; save writes to correct path |
| `test/features/lessons/data/lesson_repository_impl_test.dart` | Cache hit skips OpenAI; cache miss calls OpenAI + saves; quiz validation retry logic; Firestore write failure does not block lesson return |
| `test/features/lessons/presentation/lesson_notifier_test.dart` | Loading → success → isCompleted state transitions |
| `test/features/home/presentation/home_notifier_test.dart` | Daily lesson index derivation; recommendation ordering; completed lessons excluded from recommendations; streak delta calculation |
| `test/features/lessons/presentation/lesson_screen_test.dart` | Skeleton on loading; all sections rendered on success; error banner + retry on failure; code section hidden when empty |
| `test/features/lessons/presentation/quiz_screen_test.dart` | Correct answer green; wrong answer red; auto-advance fires after AppDurations.kQuizAutoAdvance; pass score (≥60%) shows pass screen; fail score shows retry; markLessonComplete called on pass |

**Mock strategy:**
- `mocktail` for all repository/datasource interfaces
- `fake_cloud_firestore` for Firestore interactions
- `http_mock_adapter` for Dio/OpenAI mocking
- `ProviderContainer` with explicit overrides for all providers (consistent with Sprint 1-2)

---

## 8. New Constants

### `lib/core/constants/app_routes.dart` additions
```dart
static const String learn   = '/learn';
static const String profile = '/profile';
static const String lesson  = '/lesson/:id';
static const String quiz    = '/quiz/:id';
```

### `lib/core/constants/app_durations.dart` (new file)
```dart
abstract final class AppDurations {
  static const Duration kQuizAutoAdvance = Duration(milliseconds: 1200);
  static const Duration kAnimationFast   = Duration(milliseconds: 200);
  static const Duration kAnimationSlow   = Duration(milliseconds: 400);
}
```

### `lib/core/constants/app_strings.dart` (new file)
```dart
abstract final class AppStrings {
  static const String lessonGenerationFailed = 'Lesson generation failed. Please try again.';
  static const String invalidLessonFormat    = 'Invalid lesson format.';
  static const String rateLimitMessage       = 'Too many requests. Please try again in a moment.';
  static const String noInternetMessage      = 'No internet connection.';
  static const String firestoreWriteError    = 'Could not save progress.';
}
```

---

## 9. Out of Scope (Sprint 3)

- Profile screen content (Sprint 4)
- Push notifications / daily reminders
- Streak freeze / XP shop / leaderboards
- Lesson sharing / social features
- Offline-first caching with Drift (Sprint 4)
- Real-time progress sync across devices
- Cloud Functions for API key proxying (Sprint 4+ security hardening)
