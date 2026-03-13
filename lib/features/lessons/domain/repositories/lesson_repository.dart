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
