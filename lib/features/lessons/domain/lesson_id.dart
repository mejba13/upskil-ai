/// Deterministic, collision-resistant lesson cache key.
String lessonId({
  required String track,
  required String skill,
  required int index,
}) =>
    '${track}_${skill}_$index'
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9_]'), '_')
        .replaceAll(RegExp(r'_+'), '_');
