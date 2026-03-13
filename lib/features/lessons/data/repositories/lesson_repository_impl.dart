import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:upskil_ai/core/constants/app_strings.dart';
import 'package:upskil_ai/core/error/failures.dart';
import 'package:upskil_ai/features/lessons/data/datasources/firestore_lesson_cache.dart';
import 'package:upskil_ai/features/lessons/data/datasources/openai_lesson_datasource.dart';
import 'package:upskil_ai/features/lessons/domain/lesson_id.dart' as lesson_id_util;
import 'package:upskil_ai/features/lessons/domain/repositories/lesson_repository.dart';

class LessonRepositoryImpl implements LessonRepository {
  const LessonRepositoryImpl({
    required this.openaiDatasource,
    required this.firestoreCache,
    required this.firestore,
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
      debugPrint('[LessonRepositoryImpl] Firestore cache write failed: $e');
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

      await firestore.runTransaction((transaction) async {
        final snap = await transaction.get(userRef);
        final data = snap.data() ?? {};

        // Streak calculation (atomic: read and write inside the same transaction)
        final lastDate =
            (data['lastLessonDate'] as dynamic)?.toDate() as DateTime?;
        final today = DateTime.now();
        final todayDate = DateTime(today.year, today.month, today.day);
        int streakDelta = 1;
        if (lastDate != null) {
          final lastDay =
              DateTime(lastDate.year, lastDate.month, lastDate.day);
          final diff = todayDate.difference(lastDay).inDays;
          if (diff == 0) {
            streakDelta = 0;
          } else if (diff == 1) {
            streakDelta = 1;
          } else {
            final current = (data['streakDays'] as int?) ?? 0;
            streakDelta = 1 - current;
          }
        }

        transaction.update(userRef, {
          'lessonsCompleted': FieldValue.increment(1),
          'xp': FieldValue.increment(xpEarned),
          'completedLessonIds': FieldValue.arrayUnion([lessonId]),
          'lastLessonDate': FieldValue.serverTimestamp(),
          if (streakDelta != 0) 'streakDays': FieldValue.increment(streakDelta),
        });
      });

      return null;
    } on FirebaseException catch (e) {
      return ServerFailure(e.message ?? AppStrings.firestoreWriteError);
    } catch (e) {
      return const ServerFailure(AppStrings.firestoreWriteError);
    }
  }
}
