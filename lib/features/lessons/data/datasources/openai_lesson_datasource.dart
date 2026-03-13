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

      final json = jsonDecode(content) as Map<String, dynamic>;
      json['id'] = id;
      json['isCompleted'] = false;
      return (LessonModel.fromJson(json), null);
    } on DioException catch (e) {
      if (e.response?.statusCode == 429) {
        return (null, const RateLimitFailure(AppStrings.rateLimitMessage));
      }
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout) {
        return (null, const NetworkFailure(AppStrings.noInternetMessage));
      }
      return (null, const ServerFailure(AppStrings.lessonGenerationFailed));
    } on FormatException {
      return (null, const ServerFailure(AppStrings.invalidLessonFormat));
    } catch (e) {
      return (null, const ServerFailure(AppStrings.lessonGenerationFailed));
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
