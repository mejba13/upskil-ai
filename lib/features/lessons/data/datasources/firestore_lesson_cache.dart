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
    } on FormatException {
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
