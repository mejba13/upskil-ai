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
- `BottomNavigationBar` with Home / Learn / Profile tabs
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
│       ├── notifiers/lesson_notifier.dart     # AsyncNotifierProvider<LessonEntity>
│       ├── screens/lesson_screen.dart         # rich lesson viewer
│       └── screens/quiz_screen.dart           # 5-question quiz
└── home/
    └── presentation/
        ├── notifiers/home_notifier.dart       # daily lesson + recommendations
        └── screens/home_screen.dart           # replaces placeholder
```

### 2.2 New Core Files

```
lib/core/
└── network/
    └── openai_client.dart    # Dio instance: base URL + Bearer auth header
                              # API key injected via --dart-define=OPENAI_API_KEY
```

### 2.3 Updated Files

- `lib/core/constants/app_routes.dart` — add `/lesson/:id`, `/quiz/:id`, `/learn`, `/profile`
- `lib/features/home/presentation/screens/home_screen.dart` — full rebuild
- `lib/core/router/app_router.dart` — add 4 new routes + bottom nav shell

---

## 3. Domain Layer

### 3.1 LessonEntity (Freezed)

```dart
@freezed
class LessonEntity with _$LessonEntity {
  const factory LessonEntity({
    required String id,              // deterministic: "{track}_{skill}_{index}"
    required String title,
    required String summary,
    required List<String> keyConcepts,
    required String codeExample,     // empty string if not applicable
    required String projectTask,
    required List<QuizQuestionEntity> quiz,  // always 5 questions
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
    required List<String> options,    // always 4 options
    required int answerIndex,         // 0-3
  }) = _QuizQuestionEntity;
}
```

### 3.3 LessonRepository Interface

```dart
abstract interface class LessonRepository {
  Future<(LessonEntity?, Failure?)> getLesson({
    required String uid,
    required String track,
    required String skill,
    required int lessonIndex,
    required String experienceLevel,
  });

  Future<Failure?> markLessonComplete({
    required String uid,
    required String lessonId,
  });
}
```

---

## 4. Data Layer

### 4.1 Lesson ID Convention

Deterministic ID prevents duplicate generation:
```
lessonId = "${track}_${skill}_$lessonIndex"
             .toLowerCase()
             .replaceAll(' ', '_')
// e.g. "mobile_development_flutter_0"
```

### 4.2 Cache-First Repository Logic

```
LessonRepositoryImpl.getLesson(...)
  ↓
1. firestoreLessonCache.get(uid, lessonId)
   → HIT:  return LessonModel.toEntity()
   → MISS: continue ↓
  ↓
2. openaiLessonDatasource.generate(track, skill, lessonIndex, experienceLevel)
   → SUCCESS: continue ↓
   → FAILURE: return (null, ServerFailure/NetworkFailure)
  ↓
3. firestoreLessonCache.save(uid, lessonId, lessonModel)
  ↓
4. return (lessonModel.toEntity(), null)
```

Firestore path: `users/{uid}/lessons/{lessonId}`

### 4.3 OpenAI Prompt (best practice — structured JSON output)

```
System: "You are a technical education content generator. Always respond with
         valid JSON only. No markdown, no explanation outside the JSON."

User: "Generate a rich programming lesson with this structure:
{
  \"title\": string,
  \"summary\": string (3 paragraphs),
  \"keyConcepts\": string[] (5-7 items),
  \"codeExample\": string (relevant code or empty string),
  \"projectTask\": string (1 hands-on task),
  \"quiz\": [{\"question\": string, \"options\": string[4], \"answerIndex\": 0-3}] (5 items),
  \"readTimeMin\": number
}

Topic: {skill} — Lesson {lessonIndex + 1}
Career track: {track}
Experience level: {experienceLevel}
Keep content practical, concise, and suitable for a {experienceLevel} learner."
```

### 4.4 Error Handling

| Scenario | Result |
|---|---|
| OpenAI 429 (rate limit) | Retry up to 2x via `dio_smart_retry`, then `ServerFailure` |
| OpenAI 500 | `ServerFailure("Lesson generation failed. Try again.")` |
| Malformed JSON response | Retry once with stricter prompt, then `ServerFailure` |
| No internet | `NetworkFailure("No internet connection.")` |
| Firestore write failure | Log + continue — lesson still shown, just not cached |

### 4.5 New Dependencies

```yaml
# pubspec.yaml additions
dio: ^5.7.0
dio_smart_retry: ^6.0.0
pretty_dio_logger: ^1.4.0   # dev-only, wrapped in kDebugMode guard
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

---

## 5. Presentation Layer

### 5.1 Home Screen Layout

```
AppBar: "Good morning, {firstName}"       [🔔]
──────────────────────────────────────────────
TODAY'S LESSON card (full-width, elevated)
  Career track chip  •  Skill chip
  Lesson title (2 lines max)
  ⏱ {readTimeMin} min  ████████░░ progress bar
  [ Start Lesson ]  (ElevatedButton)
──────────────────────────────────────────────
Your Progress  (row)
  📚 {lessonsCompleted} lessons
  🔥 {streakDays}-day streak
  Skill progress: ████████░░ {completed}/{total}
──────────────────────────────────────────────
Recommended for You  (horizontal scroll)
  LessonCard × 5  (next unread lessons across skills)
──────────────────────────────────────────────
BottomNavigationBar: Home | Learn | Profile
```

**Daily lesson derivation (no extra API call):**
```dart
final dayIndex = DateTime.now().difference(DateTime(2026,1,1)).inDays;
final skills = user.selectedSkills;
final skill = skills[dayIndex % skills.length];
final lessonIndex = dayIndex ~/ skills.length;
```

### 5.2 HomeNotifier

```dart
// StateNotifierProvider<HomeState>
// HomeState: { user, dailyLessonId, recommendations, isLoading }
// Reads from authNotifierProvider + computes lesson schedule locally
// No Firestore read needed — all data already in UserEntity from Sprint 1-2
```

### 5.3 LessonScreen

Scrollable single screen with sections:
1. **Header** — title, track/skill chips, read time, completion badge
2. **Summary** — body text
3. **Key Concepts** — `Wrap` of `Chip` widgets
4. **Code Example** — dark `Container` with `SelectableText` (monospace font), hidden if empty
5. **Project Task** — card with task description
6. **Take Quiz** button → `context.push('/quiz/$lessonId')`

`AsyncValue` pattern throughout: skeleton loader → content → error banner with retry.

### 5.4 QuizScreen

- One question per page, `PageView` with `physics: NeverScrollableScrollPhysics`
- Answer tap → highlight correct (green) / wrong (red) → auto-advance after 1.2s
- Final score screen:
  - ≥ 3/5 (pass): "🎉 Well done! +10 XP" → marks lesson complete in Firestore
  - < 3/5 (fail): "Almost! Review and try again" → retakes from question 1
- XP and `lessonsCompleted` incremented in `users/{uid}` on pass

### 5.5 Bottom Navigation

Three tabs wired as GoRouter shell route:
- **Home** (`/home`) — Dashboard
- **Learn** (`/learn`) — Full lesson catalog grouped by skill (list of all lessons in user's tracks)
- **Profile** (`/profile`) — Placeholder (Sprint 4)

---

## 6. Firestore Schema Extensions

Existing `users/{uid}` document gains these fields (written on first lesson complete):

```
users/{uid}:
  ...existing fields from Sprint 1-2...
  lessonsCompleted: number        // incremented on quiz pass
  streakDays: number              // updated daily on lesson completion
  lastLessonDate: Timestamp       // for streak calculation
  xp: number                      // +10 per passed quiz
  completedLessonIds: string[]    // for "Recommended" exclusion logic

users/{uid}/lessons/{lessonId}:   // subcollection
  title: string
  summary: string
  keyConcepts: string[]
  codeExample: string
  projectTask: string
  quiz: map[]
  readTimeMin: number
  isCompleted: boolean
  generatedAt: Timestamp
```

---

## 7. Testing Strategy

All new code is TDD — write failing test first, implement, verify pass.

| Test file | What it covers |
|---|---|
| `test/features/lessons/domain/lesson_entity_test.dart` | Entity field validation, default values |
| `test/features/lessons/data/lesson_model_test.dart` | `fromJson` round-trip, `toEntity()` mapping |
| `test/features/lessons/data/openai_lesson_datasource_test.dart` | Valid JSON → model; malformed JSON → retry; 429 → ServerFailure |
| `test/features/lessons/data/firestore_lesson_cache_test.dart` | Cache hit returns model; cache miss returns null; save writes correct path |
| `test/features/lessons/data/lesson_repository_impl_test.dart` | Cache-first: hit skips OpenAI; miss calls OpenAI + saves to cache |
| `test/features/lessons/presentation/lesson_notifier_test.dart` | Loading/success/error state transitions |
| `test/features/home/presentation/home_notifier_test.dart` | Daily lesson index derivation; streak calculation |
| `test/features/lessons/presentation/lesson_screen_test.dart` | Renders all sections; skeleton on loading; retry on error |
| `test/features/lessons/presentation/quiz_screen_test.dart` | Correct answer highlights green; wrong highlights red; pass/fail score screen |

**Mock strategy:** `mocktail` for all interfaces. `fake_cloud_firestore` for Firestore. Dio mocked via `http_mock_adapter`.

---

## 8. Routes Added

```dart
// app_routes.dart additions
static const String learn = '/learn';
static const String profile = '/profile';
static const String lesson = '/lesson/:id';
static const String quiz = '/quiz/:id';
```

GoRouter shell route wraps Home / Learn / Profile with `BottomNavigationBar`.

---

## 9. Out of Scope (Sprint 3)

- Profile screen (Sprint 4)
- Push notifications / reminders
- Streak freeze / XP shop
- Lesson sharing / social features
- Offline-first caching with Drift (Sprint 4)
- Real-time progress sync across devices
