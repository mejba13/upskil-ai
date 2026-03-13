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

    test('handles special chars in track', () {
      expect(lessonId(track: 'Data Science & AI', skill: 'Python', index: 0),
          'data_science_ai_python_0');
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
