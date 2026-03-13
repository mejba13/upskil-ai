# Sprint 3: AI Lesson Engine + Home Dashboard Implementation Plan

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the AI-powered lesson engine (GPT-4o-mini, Firestore cache-first) and replace the placeholder Home screen with a real Dashboard featuring daily lessons, progress tracking, and bottom navigation.

**Architecture:** Clean Architecture throughout — domain entities and repository interface first, data layer next (OpenAI datasource + Firestore cache), then presentation (Riverpod AsyncNotifier + screens). The existing Sprint 1-2 patterns (Freezed, mocktail, ProviderContainer overrides, `Provider(_ => throw UnimplementedError)`) are followed exactly.

**Tech Stack:** Flutter 3.38+, Dart 3.5+, Riverpod 2.6, GoRouter 14, Freezed 2.5, Dio 5.7, dio_smart_retry 6, OpenAI GPT-4o-mini, Cloud Firestore, mocktail, fake_cloud_firestore, http_mock_adapter

---

## Chunk 1: Foundation

### Task 1: Update pubspec.yaml

**Files:**
- Modify: `pubspec.yaml`

- [ ] **Step 1: Add new dependencies**

Open `pubspec.yaml`. Under `dependencies:` add after `local_auth`:
```yaml
  # HTTP client
  dio: ^5.7.0
  dio_smart_retry: ^6.0.0
```

Under `dependencies:` add after `dio_smart_retry: ^6.0.0`:
```yaml
  pretty_dio_logger: ^1.4.0
```
> Note: `pretty_dio_logger` MUST be in `dependencies` (not `dev_dependencies`) — `lib/` source files cannot import dev packages. Its use is gated by `kDebugMode` at runtime.

Under `dev_dependencies:` add after `fake_cloud_firestore`:
```yaml
  http_mock_adapter: ^0.6.1
```

- [ ] **Step 2: Get packages**

Run:
```bash
flutter pub get
```
Expected: "Got dependencies!" with no errors.

- [ ] **Step 3: Commit**

```bash
git add pubspec.yaml pubspec.lock
git commit -m "chore: add dio, dio_smart_retry, http_mock_adapter dependencies"
```

---

### Task 2: Extend Failure sealed class

**Files:**
- Modify: `lib/core/error/failures.dart`

- [ ] **Step 1: Write the failing test**

Create `test/core/error/failures_test.dart`:
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:upskil_ai/core/error/failures.dart';

void main() {
  group('RateLimitFailure', () {
    test('has default message', () {
      const f = RateLimitFailure();
      expect(f.message, 'Too many requests. Please try again in a moment.');
    });

    test('accepts custom message', () {
      const f = RateLimitFailure('custom');
      expect(f.message, 'custom');
    });

    test('is a Failure', () {
      expect(const RateLimitFailure(), isA<Failure>());
    });
  });
}
```

- [ ] **Step 2: Run to confirm FAIL**

```bash
flutter test test/core/error/failures_test.dart --reporter=expanded
```
Expected: FAIL — `RateLimitFailure` not defined.

- [ ] **Step 3: Add RateLimitFailure to failures.dart**

Append to `lib/core/error/failures.dart`:
```dart
final class RateLimitFailure extends Failure {
  const RateLimitFailure([super.message = 'Too many requests. Please try again in a moment.']);
}
```

- [ ] **Step 4: Run to confirm PASS**

```bash
flutter test test/core/error/failures_test.dart --reporter=expanded
```
Expected: All 3 tests PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/core/error/failures.dart test/core/error/failures_test.dart
git commit -m "feat: add RateLimitFailure to Failure sealed class"
```

---

### Task 3: Create app_strings.dart and app_durations.dart

**Files:**
- Create: `lib/core/constants/app_strings.dart`
- Create: `lib/core/constants/app_durations.dart`

- [ ] **Step 1: Write failing test first**

Create `test/core/constants/app_constants_test.dart`:
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:upskil_ai/core/constants/app_durations.dart';
import 'package:upskil_ai/core/constants/app_strings.dart';

void main() {
  test('AppDurations.kQuizAutoAdvance is 1200ms', () {
    expect(AppDurations.kQuizAutoAdvance.inMilliseconds, 1200);
  });

  test('AppStrings constants are non-empty', () {
    expect(AppStrings.lessonGenerationFailed, isNotEmpty);
    expect(AppStrings.rateLimitMessage, isNotEmpty);
    expect(AppStrings.noInternetMessage, isNotEmpty);
  });
}
```

- [ ] **Step 2: Run to confirm FAIL**

```bash
flutter test test/core/constants/app_constants_test.dart --reporter=expanded
```
Expected: FAIL — files not found.

- [ ] **Step 3: Create app_strings.dart**

```dart
// lib/core/constants/app_strings.dart
abstract final class AppStrings {
  static const String lessonGenerationFailed =
      'Lesson generation failed. Please try again.';
  static const String invalidLessonFormat = 'Invalid lesson format.';
  static const String rateLimitMessage =
      'Too many requests. Please try again in a moment.';
  static const String noInternetMessage = 'No internet connection.';
  static const String firestoreWriteError = 'Could not save progress.';
}
```

- [ ] **Step 2: Create app_durations.dart**

```dart
// lib/core/constants/app_durations.dart
abstract final class AppDurations {
  static const Duration kQuizAutoAdvance = Duration(milliseconds: 1200);
  static const Duration kAnimationFast = Duration(milliseconds: 200);
  static const Duration kAnimationSlow = Duration(milliseconds: 400);
}
```

- [ ] **Step 4: Run to confirm PASS**

```bash
flutter test test/core/constants/app_constants_test.dart --reporter=expanded
```
Expected: All tests PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/core/constants/app_strings.dart lib/core/constants/app_durations.dart \
        test/core/constants/app_constants_test.dart
git commit -m "feat: add AppStrings and AppDurations constants"
```

---

### Task 4: Update app_routes.dart and add firestoreProvider

**Files:**
- Modify: `lib/core/constants/app_routes.dart`
- Create: `lib/core/providers/firestore_provider.dart`

- [ ] **Step 1: Add new routes to AppRoutes**

In `lib/core/constants/app_routes.dart`, add after `static const String home = '/home';`:
```dart
  static const String learn = '/learn';
  static const String profile = '/profile';
  static const String lesson = '/lesson/:id';
  static const String quiz = '/quiz/:id';
```

- [ ] **Step 2: Create firestoreProvider**

Create `lib/core/providers/firestore_provider.dart`:
```dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Overridden in main.dart with FirebaseFirestore.instance
/// and in tests with FakeFirebaseFirestore().
final firestoreProvider = Provider<FirebaseFirestore>(
  (_) => throw UnimplementedError('firestoreProvider not wired'),
);
```

- [ ] **Step 3: Verify analyze passes**

```bash
flutter analyze lib/core/
```
Expected: No issues.

- [ ] **Step 4: Commit**

```bash
git add lib/core/constants/app_routes.dart lib/core/providers/firestore_provider.dart
git commit -m "feat: add lesson/quiz/learn/profile routes and firestoreProvider"
```

---

### Task 5: Create OpenAI client

**Files:**
- Create: `lib/core/network/openai_client.dart`

- [ ] **Step 1: Create the file**

```dart
// lib/core/network/openai_client.dart
import 'package:dio/dio.dart';
import 'package:dio_smart_retry/dio_smart_retry.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

/// Factory — used in main.dart override only. Never called directly.
Dio buildOpenAIClient() {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.openai.com/v1/',
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Authorization':
            'Bearer ${const String.fromEnvironment('OPENAI_API_KEY')}',
        'Content-Type': 'application/json',
      },
    ),
  );

  dio.interceptors.add(
    RetryInterceptor(
      dio: dio,
      retries: 2,
      retryableExtraStatuses: {429},
    ),
  );

  if (kDebugMode) {
    dio.interceptors.add(PrettyDioLogger());
  }

  return dio;
}

/// Overridden in main.dart with buildOpenAIClient().
/// Overridden in tests with a mock Dio via http_mock_adapter.
final openAIClientProvider = Provider<Dio>(
  (_) => throw UnimplementedError('openAIClientProvider not wired'),
);
```

- [ ] **Step 2: Verify analyze**

```bash
flutter analyze lib/core/network/openai_client.dart
```
Expected: No issues.

- [ ] **Step 3: Commit**

```bash
git add lib/core/network/openai_client.dart
git commit -m "feat: add OpenAI Dio client with retry and debug logging"
```

---

## Chunk 2: Lessons Domain Layer

### Task 6: QuizQuestionEntity

**Files:**
- Create: `test/features/lessons/domain/quiz_question_entity_test.dart`
- Create: `lib/features/lessons/domain/entities/quiz_question_entity.dart`
- Create: `lib/features/lessons/domain/entities/quiz_question_entity.freezed.dart` (generated)

- [ ] **Step 1: Write failing test**

Create `test/features/lessons/domain/quiz_question_entity_test.dart`:
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:upskil_ai/features/lessons/domain/entities/quiz_question_entity.dart';

void main() {
  group('QuizQuestionEntity', () {
    const q = QuizQuestionEntity(
      question: 'What is Flutter?',
      options: ['A framework', 'A language', 'A database', 'An OS'],
      answerIndex: 0,
    );

    test('stores question', () => expect(q.question, 'What is Flutter?'));
    test('stores 4 options', () => expect(q.options.length, 4));
    test('stores answerIndex', () => expect(q.answerIndex, 0));
    test('equality works', () {
      const q2 = QuizQuestionEntity(
        question: 'What is Flutter?',
        options: ['A framework', 'A language', 'A database', 'An OS'],
        answerIndex: 0,
      );
      expect(q, q2);
    });
  });
}
```

- [ ] **Step 2: Run to confirm FAIL**

```bash
flutter test test/features/lessons/domain/quiz_question_entity_test.dart --reporter=expanded
```
Expected: FAIL — file not found.

- [ ] **Step 3: Create the entity**

Create `lib/features/lessons/domain/entities/quiz_question_entity.dart`:
```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'quiz_question_entity.freezed.dart';

@freezed
class QuizQuestionEntity with _$QuizQuestionEntity {
  const factory QuizQuestionEntity({
    required String question,
    required List<String> options,  // always 4 items
    required int answerIndex,       // 0-3
  }) = _QuizQuestionEntity;
}
```

- [ ] **Step 4: Run code generation**

```bash
dart run build_runner build --delete-conflicting-outputs
```
Expected: Generated `quiz_question_entity.freezed.dart`.

- [ ] **Step 5: Run to confirm PASS**

```bash
flutter test test/features/lessons/domain/quiz_question_entity_test.dart --reporter=expanded
```
Expected: All 4 tests PASS.

- [ ] **Step 6: Commit**

```bash
git add lib/features/lessons/domain/entities/ \
        test/features/lessons/domain/quiz_question_entity_test.dart
git commit -m "feat: add QuizQuestionEntity (Freezed)"
```

---

### Task 7: LessonEntity

**Files:**
- Create: `test/features/lessons/domain/lesson_entity_test.dart`
- Create: `lib/features/lessons/domain/entities/lesson_entity.dart`
- Create: `lib/features/lessons/domain/entities/lesson_entity.freezed.dart` (generated)

- [ ] **Step 1: Write failing test**

Create `test/features/lessons/domain/lesson_entity_test.dart`:
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:upskil_ai/features/lessons/domain/entities/lesson_entity.dart';
import 'package:upskil_ai/features/lessons/domain/entities/quiz_question_entity.dart';

void main() {
  const question = QuizQuestionEntity(
    question: 'Q?',
    options: ['a', 'b', 'c', 'd'],
    answerIndex: 0,
  );

  const lesson = LessonEntity(
    id: 'flutter_0',
    title: 'Intro to Flutter',
    summary: 'Summary text',
    keyConcepts: ['Widgets', 'State'],
    codeExample: 'void main() {}',
    projectTask: 'Build a counter app',
    quiz: [question, question, question, question, question],
    readTimeMin: 5,
  );

  group('LessonEntity', () {
    test('isCompleted defaults to false', () {
      expect(lesson.isCompleted, false);
    });

    test('stores all fields', () {
      expect(lesson.id, 'flutter_0');
      expect(lesson.title, 'Intro to Flutter');
      expect(lesson.quiz.length, 5);
      expect(lesson.readTimeMin, 5);
    });

    test('copyWith isCompleted', () {
      final completed = lesson.copyWith(isCompleted: true);
      expect(completed.isCompleted, true);
      expect(completed.id, lesson.id);
    });

    test('equality works', () {
      const lesson2 = LessonEntity(
        id: 'flutter_0',
        title: 'Intro to Flutter',
        summary: 'Summary text',
        keyConcepts: ['Widgets', 'State'],
        codeExample: 'void main() {}',
        projectTask: 'Build a counter app',
        quiz: [question, question, question, question, question],
        readTimeMin: 5,
      );
      expect(lesson, lesson2);
    });
  });
}
```

- [ ] **Step 2: Run to confirm FAIL**

```bash
flutter test test/features/lessons/domain/lesson_entity_test.dart --reporter=expanded
```
Expected: FAIL — file not found.

- [ ] **Step 3: Create LessonEntity**

Create `lib/features/lessons/domain/entities/lesson_entity.dart`:
```dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:upskil_ai/features/lessons/domain/entities/quiz_question_entity.dart';

part 'lesson_entity.freezed.dart';

@freezed
class LessonEntity with _$LessonEntity {
  const factory LessonEntity({
    required String id,
    required String title,
    required String summary,
    required List<String> keyConcepts,
    required String codeExample,
    required String projectTask,
    required List<QuizQuestionEntity> quiz,
    required int readTimeMin,
    @Default(false) bool isCompleted,
  }) = _LessonEntity;
}
```

- [ ] **Step 4: Run code generation**

```bash
dart run build_runner build --delete-conflicting-outputs
```
Expected: Generated `lesson_entity.freezed.dart`.

- [ ] **Step 5: Run to confirm PASS**

```bash
flutter test test/features/lessons/domain/lesson_entity_test.dart --reporter=expanded
```
Expected: All 4 tests PASS.

- [ ] **Step 6: Commit**

```bash
git add lib/features/lessons/domain/entities/ \
        test/features/lessons/domain/lesson_entity_test.dart
git commit -m "feat: add LessonEntity (Freezed)"
```

---

### Task 8: lessonId utility + LessonRepository interface

**Files:**
- Create: `test/features/lessons/domain/lesson_id_test.dart`
- Create: `lib/features/lessons/domain/lesson_id.dart`
- Create: `lib/features/lessons/domain/repositories/lesson_repository.dart`

- [ ] **Step 1: Write failing test for lessonId**

Create `test/features/lessons/domain/lesson_id_test.dart`:
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:upskil_ai/features/lessons/domain/lesson_id.dart';

void main() {
  group('lessonId', () {
    test('basic case', () {
      expect(lessonId(track: 'Mobile Development', skill: 'Flutter', index: 0),
          'mobile_development_flutter_0');
    });

    test('handles iOS (Swift) — parens and spaces', () {
      expect(lessonId(track: 'Mobile Development', skill: 'iOS (Swift)', index: 1),
          'mobile_development_ios_swift_1');
    });

    test('handles slashes', () {
      expect(lessonId(track: 'Data Science & AI', skill: 'Databases (SQL)', index: 2),
          'data_science_ai_databases_sql_2');
    });

    test('collapses multiple underscores', () {
      final id = lessonId(track: 'A  B', skill: 'C  D', index: 0);
      expect(id, isNot(contains('__')));
    });

    test('is lowercase', () {
      final id = lessonId(track: 'Mobile Development', skill: 'Flutter', index: 0);
      expect(id, id.toLowerCase());
    });
  });
}
```

- [ ] **Step 2: Run to confirm FAIL**

```bash
flutter test test/features/lessons/domain/lesson_id_test.dart --reporter=expanded
```
Expected: FAIL — file not found.

- [ ] **Step 3: Create lessonId**

Create `lib/features/lessons/domain/lesson_id.dart`:
```dart
/// Deterministic, collision-resistant lesson cache key.
/// "{track}_{skill}_{index}" — lowercased, special chars → underscore,
/// multiple underscores collapsed.
String lessonId({
  required String track,
  required String skill,
  required int index,
}) =>
    '${track}_${skill}_$index'
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9_]'), '_')
        .replaceAll(RegExp(r'_+'), '_');
```

- [ ] **Step 4: Run to confirm PASS**

```bash
flutter test test/features/lessons/domain/lesson_id_test.dart --reporter=expanded
```
Expected: All 5 tests PASS.

- [ ] **Step 5: Create LessonRepository interface**

Create `lib/features/lessons/domain/repositories/lesson_repository.dart`:
```dart
// Domain layer: NO infrastructure imports (no cloud_firestore, no firebase).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upskil_ai/core/error/failures.dart';
import 'package:upskil_ai/features/lessons/domain/entities/lesson_entity.dart';

export 'package:upskil_ai/features/lessons/domain/entities/lesson_entity.dart';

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
    required int xpEarned,
  });
}

final lessonRepositoryProvider = Provider<LessonRepository>(
  (_) => throw UnimplementedError('lessonRepositoryProvider not wired'),
);
```

- [ ] **Step 6: Verify analyze**

```bash
flutter analyze lib/features/lessons/domain/
```
Expected: No issues.

- [ ] **Step 7: Commit**

```bash
git add lib/features/lessons/domain/ test/features/lessons/domain/lesson_id_test.dart
git commit -m "feat: add lessonId utility and LessonRepository interface"
```

---

## Chunk 3: Lessons Data Layer

### Task 9: LessonModel

**Files:**
- Create: `test/features/lessons/data/lesson_model_test.dart`
- Create: `lib/features/lessons/data/models/lesson_model.dart`

- [ ] **Step 1: Write failing test**

Create `test/features/lessons/data/lesson_model_test.dart`:
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:upskil_ai/features/lessons/data/models/lesson_model.dart';
import 'package:upskil_ai/features/lessons/domain/entities/lesson_entity.dart';

void main() {
  final validJson = {
    'id': 'flutter_0',
    'title': 'Intro',
    'summary': 'summary text',
    'keyConcepts': ['a', 'b'],
    'codeExample': 'void main() {}',
    'projectTask': 'Build something',
    'quiz': List.generate(5, (_) => {
      'question': 'Q?',
      'options': ['a', 'b', 'c', 'd'],
      'answerIndex': 0,
    }),
    'readTimeMin': 5,
    'isCompleted': false,
  };

  group('LessonModel', () {
    test('fromJson parses correctly', () {
      final model = LessonModel.fromJson(validJson);
      expect(model.id, 'flutter_0');
      expect(model.quiz.length, 5);
      expect(model.readTimeMin, 5);
    });

    test('toJson round-trips', () {
      final model = LessonModel.fromJson(validJson);
      final json = model.toJson();
      expect(json['id'], 'flutter_0');
      expect(json['quiz'], hasLength(5));
    });

    test('toEntity returns LessonEntity', () {
      final entity = LessonModel.fromJson(validJson).toEntity();
      expect(entity, isA<LessonEntity>());
      expect(entity.id, 'flutter_0');
    });

    test('fromJson throws on quiz.length != 5', () {
      final badJson = Map<String, dynamic>.from(validJson);
      badJson['quiz'] = [{'question': 'Q?', 'options': ['a','b','c','d'], 'answerIndex': 0}];
      expect(() => LessonModel.fromJson(badJson), throwsA(isA<FormatException>()));
    });
  });
}
```

- [ ] **Step 2: Run to confirm FAIL**

```bash
flutter test test/features/lessons/data/lesson_model_test.dart --reporter=expanded
```
Expected: FAIL.

- [ ] **Step 3: Create LessonModel**

Create `lib/features/lessons/data/models/lesson_model.dart`:
```dart
import 'package:upskil_ai/features/lessons/domain/entities/lesson_entity.dart';
import 'package:upskil_ai/features/lessons/domain/entities/quiz_question_entity.dart';

class QuizQuestionModel {
  const QuizQuestionModel({
    required this.question,
    required this.options,
    required this.answerIndex,
  });

  final String question;
  final List<String> options;
  final int answerIndex;

  factory QuizQuestionModel.fromJson(Map<String, dynamic> json) =>
      QuizQuestionModel(
        question: json['question'] as String,
        options: List<String>.from(json['options'] as List),
        answerIndex: json['answerIndex'] as int,
      );

  Map<String, dynamic> toJson() => {
        'question': question,
        'options': options,
        'answerIndex': answerIndex,
      };

  QuizQuestionEntity toEntity() => QuizQuestionEntity(
        question: question,
        options: options,
        answerIndex: answerIndex,
      );
}

class LessonModel {
  const LessonModel({
    required this.id,
    required this.title,
    required this.summary,
    required this.keyConcepts,
    required this.codeExample,
    required this.projectTask,
    required this.quiz,
    required this.readTimeMin,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final String summary;
  final List<String> keyConcepts;
  final String codeExample;
  final String projectTask;
  final List<QuizQuestionModel> quiz;
  final int readTimeMin;
  final bool isCompleted;

  factory LessonModel.fromJson(Map<String, dynamic> json) {
    final quizList = (json['quiz'] as List)
        .map((q) => QuizQuestionModel.fromJson(q as Map<String, dynamic>))
        .toList();
    if (quizList.length != 5) {
      throw FormatException(
          'quiz must have exactly 5 questions, got ${quizList.length}');
    }
    return LessonModel(
      id: json['id'] as String,
      title: json['title'] as String,
      summary: json['summary'] as String,
      keyConcepts: List<String>.from(json['keyConcepts'] as List),
      codeExample: json['codeExample'] as String? ?? '',
      projectTask: json['projectTask'] as String,
      quiz: quizList,
      readTimeMin: json['readTimeMin'] as int,
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'summary': summary,
        'keyConcepts': keyConcepts,
        'codeExample': codeExample,
        'projectTask': projectTask,
        'quiz': quiz.map((q) => q.toJson()).toList(),
        'readTimeMin': readTimeMin,
        'isCompleted': isCompleted,
      };

  LessonEntity toEntity() => LessonEntity(
        id: id,
        title: title,
        summary: summary,
        keyConcepts: keyConcepts,
        codeExample: codeExample,
        projectTask: projectTask,
        quiz: quiz.map((q) => q.toEntity()).toList(),
        readTimeMin: readTimeMin,
        isCompleted: isCompleted,
      );

  LessonModel copyWith({bool? isCompleted}) => LessonModel(
        id: id,
        title: title,
        summary: summary,
        keyConcepts: keyConcepts,
        codeExample: codeExample,
        projectTask: projectTask,
        quiz: quiz,
        readTimeMin: readTimeMin,
        isCompleted: isCompleted ?? this.isCompleted,
      );
}
```

- [ ] **Step 4: Run to confirm PASS**

```bash
flutter test test/features/lessons/data/lesson_model_test.dart --reporter=expanded
```
Expected: All 4 tests PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/lessons/data/models/ test/features/lessons/data/lesson_model_test.dart
git commit -m "feat: add LessonModel with fromJson/toJson/toEntity"
```

---

### Task 10: FirestoreLessonCache

**Files:**
- Create: `test/features/lessons/data/firestore_lesson_cache_test.dart`
- Create: `lib/features/lessons/data/datasources/firestore_lesson_cache.dart`

- [ ] **Step 1: Write failing test**

Create `test/features/lessons/data/firestore_lesson_cache_test.dart`:
```dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upskil_ai/features/lessons/data/datasources/firestore_lesson_cache.dart';
import 'package:upskil_ai/features/lessons/data/models/lesson_model.dart';

void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late FirestoreLessonCache cache;

  final quizItem = {
    'question': 'Q?',
    'options': ['a', 'b', 'c', 'd'],
    'answerIndex': 0,
  };

  final lessonData = {
    'id': 'track_skill_0',
    'title': 'Test Lesson',
    'summary': 'Summary',
    'keyConcepts': ['A'],
    'codeExample': '',
    'projectTask': 'Do it',
    'quiz': List.filled(5, quizItem),
    'readTimeMin': 3,
    'isCompleted': false,
  };

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    cache = FirestoreLessonCache(fakeFirestore);
  });

  group('FirestoreLessonCache', () {
    test('get returns null on cache miss', () async {
      final result = await cache.get(uid: 'u1', lessonId: 'missing');
      expect(result, isNull);
    });

    test('save writes to correct path', () async {
      final model = LessonModel.fromJson(lessonData);
      await cache.save(uid: 'u1', lessonId: 'track_skill_0', model: model);

      final doc = await fakeFirestore
          .collection('users')
          .doc('u1')
          .collection('lessons')
          .doc('track_skill_0')
          .get();
      expect(doc.exists, true);
      expect(doc.data()!['title'], 'Test Lesson');
    });

    test('get returns model after save', () async {
      final model = LessonModel.fromJson(lessonData);
      await cache.save(uid: 'u1', lessonId: 'track_skill_0', model: model);

      final result = await cache.get(uid: 'u1', lessonId: 'track_skill_0');
      expect(result, isNotNull);
      expect(result!.id, 'track_skill_0');
    });
  });
}
```

- [ ] **Step 2: Run to confirm FAIL**

```bash
flutter test test/features/lessons/data/firestore_lesson_cache_test.dart --reporter=expanded
```
Expected: FAIL.

- [ ] **Step 3: Create FirestoreLessonCache**

Create `lib/features/lessons/data/datasources/firestore_lesson_cache.dart`:
```dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:upskil_ai/features/lessons/data/models/lesson_model.dart';

class FirestoreLessonCache {
  const FirestoreLessonCache(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _lessonsRef(String uid) =>
      _firestore.collection('users').doc(uid).collection('lessons');

  Future<LessonModel?> get({
    required String uid,
    required String lessonId,
  }) async {
    final doc = await _lessonsRef(uid).doc(lessonId).get();
    if (!doc.exists || doc.data() == null) return null;
    try {
      return LessonModel.fromJson({...doc.data()!, 'id': lessonId});
    } catch (_) {
      return null;
    }
  }

  Future<void> save({
    required String uid,
    required String lessonId,
    required LessonModel model,
  }) async {
    await _lessonsRef(uid).doc(lessonId).set({
      ...model.toJson(),
      'generatedAt': FieldValue.serverTimestamp(),
    });
  }
}
```

- [ ] **Step 4: Run to confirm PASS**

```bash
flutter test test/features/lessons/data/firestore_lesson_cache_test.dart --reporter=expanded
```
Expected: All 3 tests PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/lessons/data/datasources/firestore_lesson_cache.dart \
        test/features/lessons/data/firestore_lesson_cache_test.dart
git commit -m "feat: add FirestoreLessonCache datasource"
```

---

### Task 11: OpenAILessonDatasource

**Files:**
- Create: `test/features/lessons/data/openai_lesson_datasource_test.dart`
- Create: `lib/features/lessons/data/datasources/openai_lesson_datasource.dart`

- [ ] **Step 1: Write failing test**

Create `test/features/lessons/data/openai_lesson_datasource_test.dart`:
```dart
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:upskil_ai/core/error/failures.dart';
import 'package:upskil_ai/features/lessons/data/datasources/openai_lesson_datasource.dart';

void main() {
  late Dio dio;
  late DioAdapter adapter;
  late OpenAILessonDatasource datasource;

  final quizItem = {
    'question': 'Q?',
    'options': ['a', 'b', 'c', 'd'],
    'answerIndex': 0,
  };

  final validLesson = {
    'title': 'Intro to Flutter',
    'summary': 'Para1\n\nPara2\n\nPara3',
    'keyConcepts': ['Widgets', 'State', 'BuildContext', 'Keys', 'Themes'],
    'codeExample': 'void main() => runApp(MyApp());',
    'projectTask': 'Build a counter app.',
    'quiz': List.filled(5, quizItem),
    'readTimeMin': 5,
  };

  final openAIResponse = {
    'choices': [
      {'message': {'content': jsonEncode(validLesson)}}
    ]
  };

  setUp(() {
    dio = Dio(BaseOptions(baseUrl: 'https://api.openai.com/v1/'));
    adapter = DioAdapter(dio: dio);
    datasource = OpenAILessonDatasource(dio);
  });

  group('OpenAILessonDatasource', () {
    test('returns LessonModel on valid response', () async {
      adapter.onPost('chat/completions',
          (server) => server.reply(200, openAIResponse));

      final (model, failure) = await datasource.generate(
        track: 'Mobile Development',
        skill: 'Flutter',
        lessonIndex: 0,
        experienceLevel: 'beginner',
      );

      expect(failure, isNull);
      expect(model, isNotNull);
      expect(model!.title, 'Intro to Flutter');
      expect(model.quiz.length, 5);
    });

    test('returns ServerFailure on 500', () async {
      adapter.onPost('chat/completions',
          (server) => server.reply(500, {'error': 'internal'}));

      final (model, failure) = await datasource.generate(
        track: 'Mobile Development',
        skill: 'Flutter',
        lessonIndex: 0,
        experienceLevel: 'beginner',
      );

      expect(model, isNull);
      expect(failure, isA<ServerFailure>());
    });

    test('returns RateLimitFailure on 429 after retries', () async {
      // Note: the test Dio is constructed without RetryInterceptor.
      // This unit-tests the error-mapping logic in isolation.
      // The retry behaviour (2 retries before RateLimitFailure) is exercised
      // by buildOpenAIClient() in integration; here we verify the catch branch.
      adapter.onPost('chat/completions',
          (server) => server.reply(429, {'error': 'rate limit'}));

      final (model, failure) = await datasource.generate(
        track: 'Mobile Development',
        skill: 'Flutter',
        lessonIndex: 0,
        experienceLevel: 'beginner',
      );

      expect(model, isNull);
      expect(failure, isA<RateLimitFailure>());
    });

    test('returns ServerFailure on malformed JSON', () async {
      final badResponse = {
        'choices': [
          {'message': {'content': 'not json at all'}}
        ]
      };
      adapter.onPost('chat/completions',
          (server) => server.reply(200, badResponse));

      final (model, failure) = await datasource.generate(
        track: 'Mobile Development',
        skill: 'Flutter',
        lessonIndex: 0,
        experienceLevel: 'beginner',
      );

      expect(model, isNull);
      expect(failure, isA<ServerFailure>());
    });
  });
}
```

- [ ] **Step 2: Run to confirm FAIL**

```bash
flutter test test/features/lessons/data/openai_lesson_datasource_test.dart --reporter=expanded
```
Expected: FAIL.

- [ ] **Step 3: Create OpenAILessonDatasource**

Create `lib/features/lessons/data/datasources/openai_lesson_datasource.dart`:
```dart
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:upskil_ai/core/constants/app_strings.dart';
import 'package:upskil_ai/core/error/failures.dart';
import 'package:upskil_ai/features/lessons/data/models/lesson_model.dart';
import 'package:upskil_ai/features/lessons/domain/lesson_id.dart';

class OpenAILessonDatasource {
  const OpenAILessonDatasource(this._dio);

  final Dio _dio;

  Future<(LessonModel?, Failure?)> generate({
    required String track,
    required String skill,
    required int lessonIndex,
    required String experienceLevel,
  }) async {
    final id = lessonId(track: track, skill: skill, index: lessonIndex);
    try {
      final result = await _requestLesson(
        track: track,
        skill: skill,
        lessonIndex: lessonIndex,
        experienceLevel: experienceLevel,
        id: id,
      );
      return result;
    } on DioException catch (e) {
      if (e.response?.statusCode == 429) {
        return (null, RateLimitFailure(AppStrings.rateLimitMessage));
      }
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout) {
        return (null, NetworkFailure(AppStrings.noInternetMessage));
      }
      return (null, ServerFailure(AppStrings.lessonGenerationFailed));
    }
  }

  Future<(LessonModel?, Failure?)> _requestLesson({
    required String track,
    required String skill,
    required int lessonIndex,
    required String experienceLevel,
    required String id,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      'chat/completions',
      data: {
        'model': 'gpt-4o-mini',
        'messages': [
          {
            'role': 'system',
            'content':
                'You are a technical education content generator. '
                'Respond with ONLY valid JSON. No markdown fences, no explanation, '
                'no text outside the JSON object.',
          },
          {
            'role': 'user',
            'content': _buildPrompt(track, skill, lessonIndex, experienceLevel),
          },
        ],
        'temperature': 0.7,
      },
    );

    final content =
        response.data!['choices'][0]['message']['content'] as String;

    try {
      final json = jsonDecode(content) as Map<String, dynamic>;
      json['id'] = id;
      json['isCompleted'] = false;
      return (LessonModel.fromJson(json), null);
    } on FormatException {
      return (null, ServerFailure(AppStrings.invalidLessonFormat));
    }
  }

  String _buildPrompt(
    String track,
    String skill,
    int lessonIndex,
    String experienceLevel,
  ) =>
      '''Generate a programming lesson as a JSON object with exactly these fields:
{
  "title": "<string>",
  "summary": "<string — 3 paragraphs separated by \\n\\n>",
  "keyConcepts": ["<string>"],
  "codeExample": "<string or empty string if not applicable>",
  "projectTask": "<string — one hands-on task>",
  "quiz": [{"question": "<string>", "options": ["<a>","<b>","<c>","<d>"], "answerIndex": <0|1|2|3>}],
  "readTimeMin": <integer>
}
quiz must have exactly 5 items. options must have exactly 4 items each.

Topic: $skill — Lesson ${lessonIndex + 1}
Career track: $track
Experience level: $experienceLevel
Keep content practical and suitable for a $experienceLevel learner.''';
}
```

- [ ] **Step 4: Run to confirm PASS**

```bash
flutter test test/features/lessons/data/openai_lesson_datasource_test.dart --reporter=expanded
```
Expected: All 4 tests PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/lessons/data/datasources/openai_lesson_datasource.dart \
        test/features/lessons/data/openai_lesson_datasource_test.dart
git commit -m "feat: add OpenAILessonDatasource with retry and error handling"
```

---

### Task 12: LessonRepositoryImpl

**Files:**
- Create: `test/features/lessons/data/lesson_repository_impl_test.dart`
- Create: `lib/features/lessons/data/repositories/lesson_repository_impl.dart`

- [ ] **Step 1: Write failing test**

Create `test/features/lessons/data/lesson_repository_impl_test.dart`:
```dart
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:upskil_ai/core/constants/app_strings.dart';
import 'package:upskil_ai/core/error/failures.dart';
import 'package:upskil_ai/features/lessons/data/datasources/firestore_lesson_cache.dart';
import 'package:upskil_ai/features/lessons/data/datasources/openai_lesson_datasource.dart';
import 'package:upskil_ai/features/lessons/data/models/lesson_model.dart';
import 'package:upskil_ai/features/lessons/data/repositories/lesson_repository_impl.dart';

class MockOpenAIDatasource extends Mock implements OpenAILessonDatasource {}

void main() {
  late MockOpenAIDatasource mockOpenAI;
  late FakeFirebaseFirestore fakeFirestore;
  late FirestoreLessonCache cache;
  late LessonRepositoryImpl repo;

  final quizItem = {
    'question': 'Q?',
    'options': ['a', 'b', 'c', 'd'],
    'answerIndex': 0,
  };

  final lessonJson = {
    'id': 'mobile_development_flutter_0',
    'title': 'Flutter Intro',
    'summary': 'Summary',
    'keyConcepts': ['Widgets'],
    'codeExample': '',
    'projectTask': 'Task',
    'quiz': List.filled(5, quizItem),
    'readTimeMin': 5,
    'isCompleted': false,
  };

  setUp(() {
    mockOpenAI = MockOpenAIDatasource();
    fakeFirestore = FakeFirebaseFirestore();
    cache = FirestoreLessonCache(fakeFirestore);
    repo = LessonRepositoryImpl(
      openaiDatasource: mockOpenAI,
      firestoreCache: cache,
      firestore: fakeFirestore,   // required — injected directly in tests
    );
  });

  group('LessonRepositoryImpl.getLesson', () {
    test('returns cached lesson without calling OpenAI', () async {
      // Pre-seed cache
      await fakeFirestore
          .collection('users')
          .doc('u1')
          .collection('lessons')
          .doc('mobile_development_flutter_0')
          .set(lessonJson);

      final (lesson, failure) = await repo.getLesson(
        uid: 'u1',
        track: 'Mobile Development',
        skill: 'Flutter',
        lessonIndex: 0,
        experienceLevel: 'beginner',
      );

      expect(failure, isNull);
      expect(lesson?.title, 'Flutter Intro');
      verifyNever(() => mockOpenAI.generate(
            track: any(named: 'track'),
            skill: any(named: 'skill'),
            lessonIndex: any(named: 'lessonIndex'),
            experienceLevel: any(named: 'experienceLevel'),
          ));
    });

    test('calls OpenAI on cache miss and caches result', () async {
      when(() => mockOpenAI.generate(
            track: any(named: 'track'),
            skill: any(named: 'skill'),
            lessonIndex: any(named: 'lessonIndex'),
            experienceLevel: any(named: 'experienceLevel'),
          )).thenAnswer((_) async => (LessonModel.fromJson(lessonJson), null));

      final (lesson, failure) = await repo.getLesson(
        uid: 'u1',
        track: 'Mobile Development',
        skill: 'Flutter',
        lessonIndex: 0,
        experienceLevel: 'beginner',
      );

      expect(failure, isNull);
      expect(lesson?.title, 'Flutter Intro');

      // Verify it was cached
      final cached = await cache.get(
          uid: 'u1', lessonId: 'mobile_development_flutter_0');
      expect(cached, isNotNull);
    });

    test('returns failure when OpenAI fails', () async {
      when(() => mockOpenAI.generate(
            track: any(named: 'track'),
            skill: any(named: 'skill'),
            lessonIndex: any(named: 'lessonIndex'),
            experienceLevel: any(named: 'experienceLevel'),
          )).thenAnswer(
              (_) async => (null, ServerFailure('generation failed')));

      final (lesson, failure) = await repo.getLesson(
        uid: 'u1',
        track: 'Mobile Development',
        skill: 'Flutter',
        lessonIndex: 0,
        experienceLevel: 'beginner',
      );

      expect(lesson, isNull);
      expect(failure, isA<ServerFailure>());
    });

    test('retries once on invalid format then returns failure', () async {
      var callCount = 0;
      when(() => mockOpenAI.generate(
            track: any(named: 'track'),
            skill: any(named: 'skill'),
            lessonIndex: any(named: 'lessonIndex'),
            experienceLevel: any(named: 'experienceLevel'),
          )).thenAnswer((_) async {
        callCount++;
        return (null, ServerFailure(AppStrings.invalidLessonFormat));
      });

      final (lesson, failure) = await repo.getLesson(
        uid: 'u1',
        track: 'Mobile Development',
        skill: 'Flutter',
        lessonIndex: 0,
        experienceLevel: 'beginner',
      );

      expect(lesson, isNull);
      expect(failure, isA<ServerFailure>());
      expect(callCount, 2); // original + 1 retry
    });
  });

  group('LessonRepositoryImpl.markLessonComplete', () {
    test('updates Firestore atomically', () async {
      // Pre-create user doc
      await fakeFirestore.collection('users').doc('u1').set({
        'lessonsCompleted': 0,
        'xp': 0,
        'completedLessonIds': <String>[],
      });

      final failure = await repo.markLessonComplete(
        uid: 'u1',
        lessonId: 'mobile_development_flutter_0',
        xpEarned: 10,
      );

      expect(failure, isNull);
      final doc =
          await fakeFirestore.collection('users').doc('u1').get();
      expect(doc.data()!['lessonsCompleted'], 1);
      expect(doc.data()!['xp'], 10);
      expect(doc.data()!['completedLessonIds'],
          contains('mobile_development_flutter_0'));
    });
  });
}
```

- [ ] **Step 2: Run to confirm FAIL**

```bash
flutter test test/features/lessons/data/lesson_repository_impl_test.dart --reporter=expanded
```
Expected: FAIL.

- [ ] **Step 3: Create LessonRepositoryImpl**

Create `lib/features/lessons/data/repositories/lesson_repository_impl.dart`:
```dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:upskil_ai/core/constants/app_strings.dart';
import 'package:upskil_ai/core/error/failures.dart';
import 'package:upskil_ai/features/lessons/data/datasources/firestore_lesson_cache.dart';
import 'package:upskil_ai/features/lessons/data/datasources/openai_lesson_datasource.dart';
import 'package:upskil_ai/features/lessons/domain/entities/lesson_entity.dart';
import 'package:upskil_ai/features/lessons/domain/lesson_id.dart'
    as lesson_id_util;
import 'package:upskil_ai/features/lessons/domain/repositories/lesson_repository.dart';

class LessonRepositoryImpl implements LessonRepository {
  const LessonRepositoryImpl({
    required this.openaiDatasource,
    required this.firestoreCache,
    required this.firestore,   // required — injected by main.dart, overridden in tests
  });

  final OpenAILessonDatasource openaiDatasource;
  final FirestoreLessonCache firestoreCache;
  final FirebaseFirestore firestore;

  @override
  Future<(LessonEntity?, Failure?)> getLesson({
    required String uid,
    required String track,
    required String skill,
    required int lessonIndex,
    required String experienceLevel,
  }) async {
    final id = lesson_id_util.lessonId(
        track: track, skill: skill, index: lessonIndex);

    // 1. Cache hit
    final cached = await firestoreCache.get(uid: uid, lessonId: id);
    if (cached != null) return (cached.toEntity(), null);

    // 2. Generate via OpenAI — retry once on invalid format
    var (model, failure) = await openaiDatasource.generate(
      track: track,
      skill: skill,
      lessonIndex: lessonIndex,
      experienceLevel: experienceLevel,
    );

    // Retry once if AI returned malformed/invalid-length JSON
    if (failure is ServerFailure &&
        failure.message == AppStrings.invalidLessonFormat) {
      final retry = await openaiDatasource.generate(
        track: track,
        skill: skill,
        lessonIndex: lessonIndex,
        experienceLevel: experienceLevel,
      );
      model = retry.$1;
      failure = retry.$2;
    }

    if (failure != null) return (null, failure);

    // 3. Cache result (write failure = log only, lesson still returned)
    try {
      await firestoreCache.save(uid: uid, lessonId: id, model: model!);
    } catch (e) {
      // Log only
    }

    return (model!.toEntity(), null);
  }

  @override
  Future<Failure?> markLessonComplete({
    required String uid,
    required String lessonId,
    required int xpEarned,
  }) async {
    try {
      final userRef = firestore.collection('users').doc(uid);
      final doc = await userRef.get();
      final data = doc.data() ?? {};

      // Streak calculation
      final lastDate = (data['lastLessonDate'] as dynamic)?.toDate() as DateTime?;
      final today = DateTime.now();
      final todayDate = DateTime(today.year, today.month, today.day);
      int streakDelta = 1;
      if (lastDate != null) {
        final lastDay =
            DateTime(lastDate.year, lastDate.month, lastDate.day);
        final diff = todayDate.difference(lastDay).inDays;
        if (diff == 0) {
          streakDelta = 0; // already completed today
        } else if (diff == 1) {
          streakDelta = 1; // consecutive day
        } else {
          // reset: set to 1 by reading current and computing delta
          final current = (data['streakDays'] as int?) ?? 0;
          streakDelta = 1 - current;
        }
      }

      await userRef.update({
        'lessonsCompleted': FieldValue.increment(1),
        'xp': FieldValue.increment(xpEarned),
        'completedLessonIds': FieldValue.arrayUnion([lessonId]),
        'lastLessonDate': FieldValue.serverTimestamp(),
        if (streakDelta != 0) 'streakDays': FieldValue.increment(streakDelta),
      });
      return null;
    } catch (e) {
      return ServerFailure(e.toString());
    }
  }
}
```

- [ ] **Step 4: Run to confirm PASS**

```bash
flutter test test/features/lessons/data/lesson_repository_impl_test.dart --reporter=expanded
```
Expected: All 4 tests PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/lessons/data/repositories/ \
        test/features/lessons/data/lesson_repository_impl_test.dart
git commit -m "feat: add LessonRepositoryImpl with cache-first strategy"
```

---

## Chunk 4: Lessons Presentation Layer

### Task 13: LessonNotifier

**Files:**
- Create: `test/features/lessons/presentation/lesson_notifier_test.dart`
- Create: `lib/features/lessons/presentation/notifiers/lesson_notifier.dart`

- [ ] **Step 1: Write failing test**

Create `test/features/lessons/presentation/lesson_notifier_test.dart`:
```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:upskil_ai/core/error/failures.dart';
import 'package:upskil_ai/features/auth/domain/entities/user_entity.dart';
import 'package:upskil_ai/features/auth/presentation/notifiers/auth_notifier.dart';
import 'package:upskil_ai/features/lessons/domain/entities/lesson_entity.dart';
import 'package:upskil_ai/features/lessons/domain/entities/quiz_question_entity.dart';
import 'package:upskil_ai/features/lessons/domain/repositories/lesson_repository.dart';
import 'package:upskil_ai/features/lessons/presentation/notifiers/lesson_notifier.dart';

class MockLessonRepository extends Mock implements LessonRepository {}

void main() {
  late MockLessonRepository mockRepo;

  const user = UserEntity(
    uid: 'u1',
    email: 'a@b.com',
    isEmailVerified: true,
    isOnboardingComplete: true,
    selectedCareerTrack: 'Mobile Development',
    selectedSkills: ['Flutter'],
    experienceLevel: 'beginner',
  );

  const question = QuizQuestionEntity(
    question: 'Q?',
    options: ['a', 'b', 'c', 'd'],
    answerIndex: 0,
  );

  const lesson = LessonEntity(
    id: 'mobile_development_flutter_0',
    title: 'Flutter Intro',
    summary: 'Summary',
    keyConcepts: ['Widgets'],
    codeExample: '',
    projectTask: 'Task',
    quiz: [question, question, question, question, question],
    readTimeMin: 5,
  );

  setUp(() {
    mockRepo = MockLessonRepository();
  });

  ProviderContainer makeContainer() => ProviderContainer(
        overrides: [
          authNotifierProvider.overrideWith(() => _FakeAuthNotifier(user)),
          lessonRepositoryProvider.overrideWithValue(mockRepo),
        ],
      );

  group('LessonNotifier', () {
    test('loads lesson successfully', () async {
      when(() => mockRepo.getLesson(
            uid: any(named: 'uid'),
            track: any(named: 'track'),
            skill: any(named: 'skill'),
            lessonIndex: any(named: 'lessonIndex'),
            experienceLevel: any(named: 'experienceLevel'),
          )).thenAnswer((_) async => (lesson, null));

      final c = makeContainer();
      addTearDown(c.dispose);

      await c.read(lessonNotifierProvider('mobile_development_flutter_0').future);
      final state = c.read(lessonNotifierProvider('mobile_development_flutter_0'));
      expect(state.value?.title, 'Flutter Intro');
    });

    test('surfaces error on failure', () async {
      when(() => mockRepo.getLesson(
            uid: any(named: 'uid'),
            track: any(named: 'track'),
            skill: any(named: 'skill'),
            lessonIndex: any(named: 'lessonIndex'),
            experienceLevel: any(named: 'experienceLevel'),
          )).thenAnswer((_) async => (null, ServerFailure('oops')));

      final c = makeContainer();
      addTearDown(c.dispose);

      await c.read(lessonNotifierProvider('mobile_development_flutter_0').future)
          .catchError((_) => null);
      final state = c.read(lessonNotifierProvider('mobile_development_flutter_0'));
      expect(state.hasError, true);
    });
  });
}

class _FakeAuthNotifier extends AsyncNotifier<UserEntity?> {
  _FakeAuthNotifier(this._user);
  final UserEntity _user;
  @override
  Future<UserEntity?> build() async => _user;
}
```

- [ ] **Step 2: Run to confirm FAIL**

```bash
flutter test test/features/lessons/presentation/lesson_notifier_test.dart --reporter=expanded
```
Expected: FAIL.

- [ ] **Step 3: Create LessonNotifier**

Create `lib/features/lessons/presentation/notifiers/lesson_notifier.dart`:
```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upskil_ai/features/auth/presentation/notifiers/auth_notifier.dart';
import 'package:upskil_ai/features/lessons/domain/entities/lesson_entity.dart';
import 'package:upskil_ai/features/lessons/domain/lesson_id.dart' as lid;
import 'package:upskil_ai/features/lessons/domain/repositories/lesson_repository.dart';

class LessonNotifier
    extends AutoDisposeFamilyAsyncNotifier<LessonEntity, String> {
  @override
  Future<LessonEntity> build(String arg) async {
    // arg is the lessonId string: "track_skill_index"
    final user = ref.watch(authNotifierProvider).requireValue!;
    final repo = ref.read(lessonRepositoryProvider);

    // Parse lessonId back to components for the repository call
    // Format: {track}_{skill}_{index} — we pass the full id as uid lookup key
    // The repository accepts uid + lessonId for cache lookup,
    // but for generation we need track/skill/index.
    // Store generation params alongside lessonId via a separate family provider.
    // Here we use the lessonParamsProvider to get generation params.
    final params = ref.read(lessonParamsProvider(arg));

    final (lesson, failure) = await repo.getLesson(
      uid: user.uid,
      track: params.track,
      skill: params.skill,
      lessonIndex: params.index,
      experienceLevel: user.experienceLevel ?? 'beginner',
    );

    if (failure != null) throw failure;
    return lesson!;
  }
}

final lessonNotifierProvider = AsyncNotifierProvider.autoDispose
    .family<LessonNotifier, LessonEntity, String>(LessonNotifier.new);

/// Holds generation params so LessonNotifier can call the repo correctly.
/// Must be set before navigating to LessonScreen.
class LessonParams {
  const LessonParams({
    required this.track,
    required this.skill,
    required this.index,
  });
  final String track;
  final String skill;
  final int index;
}

final lessonParamsProvider =
    Provider.autoDispose.family<LessonParams, String>((ref, lessonId) {
  // Fallback — should be overridden by the caller before navigation
  final parts = lessonId.split('_');
  final index = int.tryParse(parts.last) ?? 0;
  return LessonParams(
    track: parts.length > 2 ? parts.sublist(0, parts.length - 2).join('_') : '',
    skill: parts.length > 1 ? parts[parts.length - 2] : '',
    index: index,
  );
});
```

- [ ] **Step 4: Run to confirm PASS**

```bash
flutter test test/features/lessons/presentation/lesson_notifier_test.dart --reporter=expanded
```
Expected: All 2 tests PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/lessons/presentation/notifiers/ \
        test/features/lessons/presentation/lesson_notifier_test.dart
git commit -m "feat: add LessonNotifier (AutoDisposeFamilyAsyncNotifier)"
```

---

### Task 14: LessonScreen and QuizScreen (placeholder widgets first, then real UI)

**Files:**
- Create: `lib/features/lessons/presentation/screens/lesson_screen.dart`
- Create: `lib/features/lessons/presentation/screens/quiz_screen.dart`
- Create: `lib/features/home/presentation/screens/learn_screen.dart`
- Create: `lib/features/home/presentation/screens/profile_screen.dart`

- [ ] **Step 1: Create LessonScreen**

Create `lib/features/lessons/presentation/screens/lesson_screen.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:upskil_ai/core/constants/app_routes.dart';
import 'package:upskil_ai/core/theme/app_colors.dart';
import 'package:upskil_ai/core/theme/app_spacing.dart';
import 'package:upskil_ai/features/lessons/domain/entities/lesson_entity.dart';
import 'package:upskil_ai/features/lessons/presentation/notifiers/lesson_notifier.dart';

class LessonScreen extends ConsumerWidget {
  const LessonScreen({super.key, required this.lessonId});

  final String lessonId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(lessonNotifierProvider(lessonId));

    return Scaffold(
      appBar: AppBar(title: const Text('Lesson')),
      body: state.when(
        loading: () => const _LessonSkeleton(),
        error: (e, _) => _ErrorBanner(
          message: e.toString(),
          onRetry: () => ref.invalidate(lessonNotifierProvider(lessonId)),
        ),
        data: (lesson) => _LessonContent(lesson: lesson),
      ),
    );
  }
}

class _LessonContent extends StatelessWidget {
  const _LessonContent({required this.lesson});

  final LessonEntity lesson;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Text(lesson.title,
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.sm),
          Row(children: [
            _Chip('⏱ ${lesson.readTimeMin} min'),
            const SizedBox(width: AppSpacing.sm),
            if (lesson.isCompleted) _Chip('✓ Completed', color: AppColors.successGreen),
          ]),
          const SizedBox(height: AppSpacing.lg),

          // Summary
          _SectionHeader('Summary'),
          Text(lesson.summary),
          const SizedBox(height: AppSpacing.lg),

          // Key Concepts
          _SectionHeader('Key Concepts'),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: lesson.keyConcepts
                .map((c) => Chip(label: Text(c)))
                .toList(),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Code Example
          if (lesson.codeExample.isNotEmpty) ...[
            _SectionHeader('Code Example'),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.darkSurface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(
                lesson.codeExample,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  color: Colors.white,
                  fontSize: 13,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],

          // Project Task
          _SectionHeader('Project Task'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text(lesson.projectTask),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          // Take Quiz button
          if (!lesson.isCompleted)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => context.push('/quiz/$lessonId'),
                child: const Text('Take Quiz'),
              ),
            ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Text(title,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700)),
      );
}

class _Chip extends StatelessWidget {
  const _Chip(this.label, {this.color});
  final String label;
  final Color? color;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm, vertical: 4),
        decoration: BoxDecoration(
          color: (color ?? AppColors.primaryBlue).withOpacity(0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label,
            style: TextStyle(
                color: color ?? AppColors.primaryBlue,
                fontSize: 12,
                fontWeight: FontWeight.w600)),
      );
}

class _LessonSkeleton extends StatelessWidget {
  const _LessonSkeleton();
  @override
  Widget build(BuildContext context) => const Center(
        child: CircularProgressIndicator(),
      );
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: AppColors.errorRed),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
                onPressed: onRetry, child: const Text('Try Again')),
          ],
        ),
      );
}
```

- [ ] **Step 2: Create QuizScreen**

Create `lib/features/lessons/presentation/screens/quiz_screen.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:upskil_ai/core/constants/app_durations.dart';
import 'package:upskil_ai/core/theme/app_colors.dart';
import 'package:upskil_ai/core/theme/app_spacing.dart';
import 'package:upskil_ai/features/auth/presentation/notifiers/auth_notifier.dart';
import 'package:upskil_ai/features/lessons/domain/entities/lesson_entity.dart';
import 'package:upskil_ai/features/lessons/domain/entities/quiz_question_entity.dart';
import 'package:upskil_ai/features/lessons/domain/repositories/lesson_repository.dart';
import 'package:upskil_ai/features/lessons/presentation/notifiers/lesson_notifier.dart';

class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({super.key, required this.lessonId});
  final String lessonId;

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  late PageController _pageController;
  int _currentQuestion = 0;
  int _score = 0;
  int? _selectedAnswer;
  bool _answered = false;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onAnswerTap(int index, int correctIndex) {
    if (_answered) return;
    setState(() {
      _selectedAnswer = index;
      _answered = true;
      if (index == correctIndex) _score++;
    });

    Future.delayed(AppDurations.kQuizAutoAdvance, () {
      if (!mounted) return;
      final lessonState = ref.read(lessonNotifierProvider(widget.lessonId));
      final quizLength = lessonState.value?.quiz.length ?? 5;
      if (_currentQuestion < quizLength - 1) {
        _pageController.nextPage(
          duration: AppDurations.kAnimationFast,
          curve: Curves.easeInOut,
        );
        setState(() {
          _currentQuestion++;
          _selectedAnswer = null;
          _answered = false;
        });
      } else {
        setState(() => _finished = true);
      }
    });
  }

  Future<void> _onPass(LessonEntity lesson) async {
    final user = ref.read(authNotifierProvider).valueOrNull;
    if (user == null) return;
    await ref.read(lessonRepositoryProvider).markLessonComplete(
          uid: user.uid,
          lessonId: widget.lessonId,
          xpEarned: 10,
        );
    if (mounted) context.go('/home');
  }

  void _retry() {
    setState(() {
      _currentQuestion = 0;
      _score = 0;
      _selectedAnswer = null;
      _answered = false;
      _finished = false;
    });
    _pageController.jumpToPage(0);
  }

  @override
  Widget build(BuildContext context) {
    final lessonState = ref.watch(lessonNotifierProvider(widget.lessonId));

    return Scaffold(
      appBar: AppBar(title: const Text('Quiz')),
      body: lessonState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (lesson) {
          if (_finished) {
            return _ScoreScreen(
              score: _score,
              total: lesson.quiz.length,
              onPass: () => _onPass(lesson),
              onRetry: _retry,
            );
          }
          return _QuizBody(
            quiz: lesson.quiz,
            currentQuestion: _currentQuestion,
            selectedAnswer: _selectedAnswer,
            answered: _answered,
            pageController: _pageController,
            onAnswerTap: _onAnswerTap,
          );
        },
      ),
    );
  }
}

class _QuizBody extends StatelessWidget {
  const _QuizBody({
    required this.quiz,
    required this.currentQuestion,
    required this.selectedAnswer,
    required this.answered,
    required this.pageController,
    required this.onAnswerTap,
  });

  final List<QuizQuestionEntity> quiz;
  final int currentQuestion;
  final int? selectedAnswer;
  final bool answered;
  final PageController pageController;
  final void Function(int index, int correctIndex) onAnswerTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        LinearProgressIndicator(
          value: (currentQuestion + 1) / quiz.length,
          color: AppColors.primaryBlue,
        ),
        Expanded(
          child: PageView.builder(
            controller: pageController,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: quiz.length,
            itemBuilder: (_, i) {
              final q = quiz[i];
              return Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Question ${i + 1} of ${quiz.length}',
                        style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: AppSpacing.md),
                    Text(q.question,
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: AppSpacing.lg),
                    ...List.generate(
                      q.options.length,
                      (optIdx) => _AnswerTile(
                        label: q.options[optIdx],
                        index: optIdx,
                        correctIndex: q.answerIndex,
                        selectedAnswer: selectedAnswer,
                        answered: answered,
                        onTap: () => onAnswerTap(optIdx, q.answerIndex),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _AnswerTile extends StatelessWidget {
  const _AnswerTile({
    required this.label,
    required this.index,
    required this.correctIndex,
    required this.selectedAnswer,
    required this.answered,
    required this.onTap,
  });

  final String label;
  final int index;
  final int correctIndex;
  final int? selectedAnswer;
  final bool answered;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Color? tileColor;
    if (answered) {
      if (index == correctIndex) tileColor = AppColors.successGreen.withOpacity(0.15);
      if (index == selectedAnswer && selectedAnswer != correctIndex) {
        tileColor = AppColors.errorRed.withOpacity(0.15);
      }
    }

    return Card(
      color: tileColor,
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ListTile(
        title: Text(label),
        onTap: answered ? null : onTap,
      ),
    );
  }
}

class _ScoreScreen extends StatelessWidget {
  const _ScoreScreen({
    required this.score,
    required this.total,
    required this.onPass,
    required this.onRetry,
  });

  final int score;
  final int total;
  final VoidCallback onPass;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final passed = score / total >= 0.6;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(passed ? '🎉' : '📚',
                style: const TextStyle(fontSize: 64)),
            const SizedBox(height: AppSpacing.md),
            Text(
              passed ? 'Well done! +10 XP' : 'Almost! Review and try again',
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text('$score / $total correct',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: passed ? onPass : onRetry,
                child: Text(passed ? 'Continue' : 'Try Again'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 3: Create placeholder Learn and Profile screens**

Create `lib/features/home/presentation/screens/learn_screen.dart`:
```dart
import 'package:flutter/material.dart';

class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(child: Text('Learn — Sprint 4')),
      );
}
```

Create `lib/features/home/presentation/screens/profile_screen.dart`:
```dart
import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(child: Text('Profile — Sprint 4')),
      );
}
```

- [ ] **Step 4: Verify analyze**

```bash
flutter analyze lib/features/lessons/ lib/features/home/
```
Expected: No issues.

- [ ] **Step 5: Commit**

```bash
git add lib/features/lessons/presentation/screens/ \
        lib/features/home/presentation/screens/learn_screen.dart \
        lib/features/home/presentation/screens/profile_screen.dart
git commit -m "feat: add LessonScreen, QuizScreen, Learn and Profile placeholders"
```

---

## Chunk 5: Home Dashboard + Router Migration

### Task 15: HomeState and HomeNotifier

**Files:**
- Create: `test/features/home/presentation/home_notifier_test.dart`
- Create: `lib/features/home/presentation/notifiers/home_notifier.dart`

- [ ] **Step 1: Write failing test**

Create `test/features/home/presentation/home_notifier_test.dart`:
```dart
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upskil_ai/core/providers/firestore_provider.dart';
import 'package:upskil_ai/features/auth/domain/entities/user_entity.dart';
import 'package:upskil_ai/features/auth/presentation/notifiers/auth_notifier.dart';
import 'package:upskil_ai/features/home/presentation/notifiers/home_notifier.dart';

void main() {
  late FakeFirebaseFirestore fakeFirestore;

  const user = UserEntity(
    uid: 'u1',
    email: 'a@b.com',
    isEmailVerified: true,
    isOnboardingComplete: true,
    selectedCareerTrack: 'Mobile Development',
    selectedSkills: ['Flutter', 'React Native'],
    experienceLevel: 'beginner',
  );

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
  });

  ProviderContainer makeContainer() => ProviderContainer(
        overrides: [
          authNotifierProvider.overrideWith(() => _FakeAuthNotifier(user)),
          firestoreProvider.overrideWithValue(fakeFirestore),
        ],
      );

  group('HomeNotifier', () {
    test('builds with default progress when no Firestore data', () async {
      final c = makeContainer();
      addTearDown(c.dispose);

      final state = await c.read(homeNotifierProvider.future);
      expect(state.lessonsCompleted, 0);
      expect(state.streakDays, 0);
      expect(state.xp, 0);
      expect(state.dailySkill, isIn(['Flutter', 'React Native']));
    });

    test('reads lessonsCompleted from Firestore', () async {
      await fakeFirestore.collection('users').doc('u1').set({
        'lessonsCompleted': 5,
        'streakDays': 3,
        'xp': 50,
        'completedLessonIds': <String>[],
      });

      final c = makeContainer();
      addTearDown(c.dispose);

      final state = await c.read(homeNotifierProvider.future);
      expect(state.lessonsCompleted, 5);
      expect(state.streakDays, 3);
      expect(state.xp, 50);
    });

    test('daily lesson id is deterministic', () async {
      final c1 = makeContainer();
      final c2 = makeContainer();
      addTearDown(c1.dispose);
      addTearDown(c2.dispose);

      final s1 = await c1.read(homeNotifierProvider.future);
      final s2 = await c2.read(homeNotifierProvider.future);
      expect(s1.dailyLessonId, s2.dailyLessonId);
    });

    test('recommendations exclude completed lessons', () async {
      final completedId = _computeDailyId(user.selectedSkills, user.selectedCareerTrack!);
      await fakeFirestore.collection('users').doc('u1').set({
        'completedLessonIds': [completedId],
      });

      final c = makeContainer();
      addTearDown(c.dispose);

      final state = await c.read(homeNotifierProvider.future);
      expect(state.recommendedLessonIds, isNot(contains(completedId)));
    });
  });
}

String _computeDailyId(List<String> skills, String track) {
  final dayIndex = DateTime.now().difference(DateTime(2026, 1, 1)).inDays;
  final skill = skills[dayIndex % skills.length];
  final index = dayIndex ~/ skills.length;
  return '${track}_${skill}_$index'
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9_]'), '_')
      .replaceAll(RegExp(r'_+'), '_');
}

class _FakeAuthNotifier extends AsyncNotifier<UserEntity?> {
  _FakeAuthNotifier(this._user);
  final UserEntity _user;
  @override
  Future<UserEntity?> build() async => _user;
}
```

- [ ] **Step 2: Run to confirm FAIL**

```bash
flutter test test/features/home/presentation/home_notifier_test.dart --reporter=expanded
```
Expected: FAIL.

- [ ] **Step 3: Create HomeState and HomeNotifier**

Create `lib/features/home/presentation/notifiers/home_notifier.dart`:
```dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upskil_ai/core/providers/firestore_provider.dart';
import 'package:upskil_ai/features/auth/domain/entities/user_entity.dart';
import 'package:upskil_ai/features/auth/presentation/notifiers/auth_notifier.dart';
import 'package:upskil_ai/features/lessons/domain/lesson_id.dart';

part 'home_notifier.freezed.dart';

@freezed
class HomeState with _$HomeState {
  const factory HomeState({
    required UserEntity user,
    required String dailyLessonId,
    required String dailySkill,
    required List<String> recommendedLessonIds,
    @Default(0) int lessonsCompleted,
    @Default(0) int streakDays,
    @Default(0) int xp,
  }) = _HomeState;
}

class HomeNotifier extends AsyncNotifier<HomeState> {
  @override
  Future<HomeState> build() async {
    final user = ref.watch(authNotifierProvider).requireValue!;
    final firestore = ref.read(firestoreProvider);

    final doc =
        await firestore.collection('users').doc(user.uid).get();
    final data = doc.data() ?? {};

    final dayIndex =
        DateTime.now().difference(DateTime(2026, 1, 1)).inDays;
    final skills = user.selectedSkills;
    final track = user.selectedCareerTrack ?? '';

    final dailySkill = skills[dayIndex % skills.length];
    final dailyLessonIndex = dayIndex ~/ skills.length;
    final dailyId = lessonId(
        track: track, skill: dailySkill, index: dailyLessonIndex);

    final completed =
        List<String>.from(data['completedLessonIds'] ?? <String>[]);

    final recommendations = _buildRecommendations(
      skills: skills,
      track: track,
      completed: completed,
      count: 5,
      startDayIndex: dayIndex + 1,
    );

    return HomeState(
      user: user,
      dailyLessonId: dailyId,
      dailySkill: dailySkill,
      recommendedLessonIds: recommendations,
      lessonsCompleted: (data['lessonsCompleted'] as int?) ?? 0,
      streakDays: (data['streakDays'] as int?) ?? 0,
      xp: (data['xp'] as int?) ?? 0,
    );
  }

  List<String> _buildRecommendations({
    required List<String> skills,
    required String track,
    required List<String> completed,
    required int count,
    required int startDayIndex,
  }) {
    final result = <String>[];
    var idx = startDayIndex;
    final completedSet = completed.toSet();

    while (result.length < count && idx < startDayIndex + 200) {
      final skill = skills[idx % skills.length];
      final lessonIndex = idx ~/ skills.length;
      final id = lessonId(track: track, skill: skill, index: lessonIndex);
      if (!completedSet.contains(id)) result.add(id);
      idx++;
    }

    return result;
  }
}

final homeNotifierProvider =
    AsyncNotifierProvider<HomeNotifier, HomeState>(HomeNotifier.new);
```

- [ ] **Step 4: Run code generation**

```bash
dart run build_runner build --delete-conflicting-outputs
```
Expected: Generates `home_notifier.freezed.dart`.

- [ ] **Step 5: Run to confirm PASS**

```bash
flutter test test/features/home/presentation/home_notifier_test.dart --reporter=expanded
```
Expected: All 4 tests PASS.

- [ ] **Step 6: Commit**

```bash
git add lib/features/home/presentation/notifiers/ \
        test/features/home/presentation/home_notifier_test.dart
git commit -m "feat: add HomeState (Freezed) and HomeNotifier"
```

---

### Task 16: Rebuild HomeScreen

**Files:**
- Modify: `lib/features/home/presentation/screens/home_screen.dart`

- [ ] **Step 1: Rewrite home_screen.dart**

Replace the entire file contents:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:upskil_ai/core/theme/app_colors.dart';
import 'package:upskil_ai/core/theme/app_spacing.dart';
import 'package:upskil_ai/features/home/presentation/notifiers/home_notifier.dart';
import 'package:upskil_ai/features/lessons/presentation/notifiers/lesson_notifier.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeNotifierProvider);

    return Scaffold(
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline,
                  size: 48, color: AppColors.errorRed),
              const SizedBox(height: 16),
              Text(e.toString(), textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(homeNotifierProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (home) => CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              title: Text(
                'Good morning, ${home.user.displayName?.split(' ').first ?? 'Learner'}!',
              ),
              actions: const [
                Padding(
                  padding: EdgeInsets.only(right: AppSpacing.md),
                  child: Icon(Icons.notifications_outlined),
                ),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Today's Lesson card
                  _DailyLessonCard(
                    lessonId: home.dailyLessonId,
                    skill: home.dailySkill,
                    track: home.user.selectedCareerTrack ?? '',
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Progress row
                  _ProgressRow(
                    lessonsCompleted: home.lessonsCompleted,
                    streakDays: home.streakDays,
                    xp: home.xp,
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Recommended
                  Text('Recommended for You',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                ]),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 160,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  itemCount: home.recommendedLessonIds.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(width: AppSpacing.md),
                  itemBuilder: (_, i) => _RecommendationCard(
                    lessonId: home.recommendedLessonIds[i],
                  ),
                ),
              ),
            ),
            const SliverPadding(
                padding: EdgeInsets.only(bottom: AppSpacing.xl)),
          ],
        ),
      ),
    );
  }
}

class _DailyLessonCard extends ConsumerWidget {
  const _DailyLessonCard({
    required this.lessonId,
    required this.skill,
    required this.track,
  });

  final String lessonId;
  final String skill;
  final String track;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              _SmallChip(track),
              const SizedBox(width: AppSpacing.sm),
              _SmallChip(skill, color: AppColors.accentOrange),
            ]),
            const SizedBox(height: AppSpacing.sm),
            Text("Today's Lesson",
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => context.push('/lesson/$lessonId'),
                child: const Text('Start Lesson'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({
    required this.lessonsCompleted,
    required this.streakDays,
    required this.xp,
  });

  final int lessonsCompleted;
  final int streakDays;
  final int xp;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _StatTile('📚', '$lessonsCompleted', 'Lessons'),
        _StatTile('🔥', '$streakDays', 'Day Streak'),
        _StatTile('⭐', '$xp', 'XP'),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile(this.icon, this.value, this.label);
  final String icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(icon, style: const TextStyle(fontSize: 24)),
          Text(value,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800)),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      );
}

class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard({required this.lessonId});
  final String lessonId;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push('/lesson/$lessonId'),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 160,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.menu_book_rounded,
                color: AppColors.primaryBlue, size: 32),
            const SizedBox(height: AppSpacing.sm),
            Text(
              lessonId.replaceAll('_', ' '),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _SmallChip extends StatelessWidget {
  const _SmallChip(this.label, {this.color});
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
        decoration: BoxDecoration(
          color: (color ?? AppColors.primaryBlue).withOpacity(0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: color ?? AppColors.primaryBlue,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
}
```

- [ ] **Step 2: Verify analyze**

```bash
flutter analyze lib/features/home/
```
Expected: No issues.

- [ ] **Step 3: Commit**

```bash
git add lib/features/home/presentation/screens/home_screen.dart
git commit -m "feat: rebuild HomeScreen with dashboard layout"
```

---

### Task 17: AppShell + GoRouter ShellRoute Migration

**Files:**
- Create: `lib/core/router/app_shell.dart`
- Modify: `lib/core/router/app_router.dart`
- Modify: `lib/core/constants/app_routes.dart` (confirm routes added in Task 4)

- [ ] **Step 1: Create AppShell**

Create `lib/core/router/app_shell.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:upskil_ai/core/constants/app_routes.dart';
import 'package:upskil_ai/core/theme/app_colors.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  static int _tabIndex(String location) {
    if (location.startsWith(AppRoutes.learn)) return 1;
    if (location.startsWith(AppRoutes.profile)) return 2;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex(location),
        selectedItemColor: AppColors.primaryBlue,
        onTap: (i) {
          switch (i) {
            case 0:
              context.go(AppRoutes.home);
            case 1:
              context.go(AppRoutes.learn);
            case 2:
              context.go(AppRoutes.profile);
          }
        },
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home'),
          BottomNavigationBarItem(
              icon: Icon(Icons.menu_book_outlined),
              activeIcon: Icon(Icons.menu_book),
              label: 'Learn'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profile'),
        ],
      ),
    );
  }
}
```

- [ ] **Step 2: Rewrite app_router.dart with ShellRoute**

Replace the full contents of `lib/core/router/app_router.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:upskil_ai/core/constants/app_routes.dart';
import 'package:upskil_ai/core/router/app_shell.dart';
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

final appRouterProvider = Provider<GoRouter>((ref) {
  final listenable = ValueNotifier<int>(0);
  ref.listen(authNotifierProvider, (_, __) => listenable.value++);
  ref.onDispose(listenable.dispose);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: listenable,
    redirect: (context, state) {
      final authState = ref.read(authNotifierProvider);
      if (authState.isLoading) return null;
      final user = authState.valueOrNull;

      final location = state.uri.toString();
      final onPublicRoute = location == AppRoutes.splash ||
          location == AppRoutes.welcome ||
          location == AppRoutes.login ||
          location == AppRoutes.signup;

      if (user == null) {
        if (onPublicRoute) return null;
        return AppRoutes.welcome;
      }

      if (user.isNewUser && location != AppRoutes.assessment) {
        return AppRoutes.assessment;
      }

      if (!user.isNewUser && onPublicRoute) {
        return AppRoutes.home;
      }

      return null;
    },
    routes: [
      // Public routes
      GoRoute(
          path: AppRoutes.splash,
          builder: (_, __) => const SplashScreen()),
      GoRoute(
          path: AppRoutes.welcome,
          builder: (_, __) => const WelcomeScreen()),
      GoRoute(
          path: AppRoutes.login,
          builder: (_, __) => const LoginScreen()),
      GoRoute(
          path: AppRoutes.signup,
          builder: (_, __) => const SignupScreen()),
      GoRoute(
          path: AppRoutes.assessment,
          builder: (_, __) => const AssessmentScreen()),

      // Lesson + Quiz (outside shell — full-screen, no bottom nav)
      GoRoute(
        path: '/lesson/:id',
        builder: (context, state) =>
            LessonScreen(lessonId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/quiz/:id',
        builder: (context, state) =>
            QuizScreen(lessonId: state.pathParameters['id']!),
      ),

      // Shell: Home / Learn / Profile with BottomNavigationBar
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
              path: AppRoutes.home,
              builder: (_, __) => const HomeScreen()),
          GoRoute(
              path: AppRoutes.learn,
              builder: (_, __) => const LearnScreen()),
          GoRoute(
              path: AppRoutes.profile,
              builder: (_, __) => const ProfileScreen()),
        ],
      ),
    ],
  );
});
```

- [ ] **Step 3: Verify analyze**

```bash
flutter analyze lib/core/router/
```
Expected: No issues.

- [ ] **Step 4: Commit**

```bash
git add lib/core/router/app_shell.dart lib/core/router/app_router.dart
git commit -m "feat: add AppShell and migrate router to ShellRoute with bottom nav"
```

---

### Task 18: Wire providers in main.dart + run all tests

**Files:**
- Modify: `lib/main.dart`

- [ ] **Step 1: Update main.dart**

The commented-out Firebase block in `main.dart` is updated to include the new Sprint 3 providers. The stub `main()` does not need new providers (tests override individually). Update the comment block to document Sprint 3 wiring:

Open `lib/main.dart`. Replace the comment block (lines 6–38) with:
```dart
// MANUAL STEP REQUIRED before running on device:
// 1. Create a Firebase project at https://console.firebase.google.com
// 2. Enable Email/Password, Google, Apple, GitHub in Authentication
// 3. Create a Firestore database
// 4. Run: flutterfire configure
// 5. Uncomment and complete the main() below:
//
// import 'package:dio/dio.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'firebase_options.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:google_sign_in/google_sign_in.dart';
// import 'package:upskil_ai/core/network/openai_client.dart';
// import 'package:upskil_ai/core/providers/firestore_provider.dart';
// import 'package:upskil_ai/features/auth/data/datasources/firebase_auth_datasource.dart';
// import 'package:upskil_ai/features/auth/data/repositories/auth_repository_impl.dart';
// import 'package:upskil_ai/features/auth/presentation/notifiers/auth_notifier.dart';
// import 'package:upskil_ai/features/lessons/data/datasources/firestore_lesson_cache.dart';
// import 'package:upskil_ai/features/lessons/data/datasources/openai_lesson_datasource.dart';
// import 'package:upskil_ai/features/lessons/data/repositories/lesson_repository_impl.dart';
// import 'package:upskil_ai/features/lessons/domain/repositories/lesson_repository.dart';
//
// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
//   final firestore = FirebaseFirestore.instance;
//   final openaiDio = buildOpenAIClient();
//   final authRepo = AuthRepositoryImpl(
//     FirebaseAuthDataSource(
//       firebaseAuth: FirebaseAuth.instance,
//       firestore: firestore,
//       googleSignIn: GoogleSignIn(),
//     ),
//   );
//   final lessonRepo = LessonRepositoryImpl(
//     openaiDatasource: OpenAILessonDatasource(openaiDio),
//     firestoreCache: FirestoreLessonCache(firestore),
//     firestore: firestore,
//   );
//   runApp(
//     ProviderScope(
//       overrides: [
//         authRepositoryProvider.overrideWithValue(authRepo),
//         lessonRepositoryProvider.overrideWithValue(lessonRepo),
//         firestoreProvider.overrideWithValue(firestore),
//         openAIClientProvider.overrideWithValue(openaiDio),
//       ],
//       child: const UpSkilApp(),
//     ),
//   );
// }
```

- [ ] **Step 2: Run full test suite**

```bash
flutter test --reporter=expanded
```
Expected: All tests PASS. Note the count — should be 60+ tests.

- [ ] **Step 3: Run analyzer**

```bash
flutter analyze
```
Expected: No issues.

- [ ] **Step 4: Commit**

```bash
git add lib/main.dart
git commit -m "docs: update main.dart with Sprint 3 provider wiring instructions"
```

- [ ] **Step 5: Final commit**

```bash
git add -A
git commit -m "feat: Sprint 3 complete — AI Lesson Engine + Home Dashboard" --allow-empty
```

---

## Summary

| Chunk | Tasks | Files Created | Tests |
|---|---|---|---|
| 1 Foundation | 1-5 | pubspec, failures, app_strings, app_durations, app_routes, openai_client, firestoreProvider | 3 test files |
| 2 Domain | 6-8 | quiz_question_entity, lesson_entity, lesson_id, lesson_repository | 3 test files |
| 3 Data | 9-12 | lesson_model, firestore_lesson_cache, openai_datasource, repo_impl | 4 test files |
| 4 Presentation | 13-14 | lesson_notifier, lesson_screen, quiz_screen, learn_screen, profile_screen | 1 test file |
| 5 Home+Router | 15-18 | home_notifier, HomeState, home_screen, app_shell, app_router | 1 test file |

**Run full suite at end:** `flutter test --reporter=expanded`
