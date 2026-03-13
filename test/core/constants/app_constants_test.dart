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
