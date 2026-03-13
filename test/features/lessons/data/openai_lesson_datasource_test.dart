import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:upskil_ai/core/constants/app_strings.dart';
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
          (server) => server.reply(200, openAIResponse),
          data: Matchers.any);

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
          (server) => server.reply(500, {'error': 'internal'}),
          data: Matchers.any);

      final (model, failure) = await datasource.generate(
        track: 'Mobile Development',
        skill: 'Flutter',
        lessonIndex: 0,
        experienceLevel: 'beginner',
      );

      expect(model, isNull);
      expect(failure, isA<ServerFailure>());
    });

    test('returns RateLimitFailure on 429', () async {
      // Note: test Dio has no RetryInterceptor — tests error-mapping in isolation.
      adapter.onPost('chat/completions',
          (server) => server.reply(429, {'error': 'rate limit'}),
          data: Matchers.any);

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
          (server) => server.reply(200, badResponse),
          data: Matchers.any);

      final (model, failure) = await datasource.generate(
        track: 'Mobile Development',
        skill: 'Flutter',
        lessonIndex: 0,
        experienceLevel: 'beginner',
      );

      expect(model, isNull);
      expect(failure, isA<ServerFailure>());
      expect(failure!.message, AppStrings.invalidLessonFormat);
    });

    test('connection timeout maps to NetworkFailure', () async {
      adapter.onPost(
        'chat/completions',
        (server) => server.throws(
          400,
          DioException(
            requestOptions: RequestOptions(),
            type: DioExceptionType.connectionTimeout,
          ),
        ),
        data: Matchers.any,
      );

      final (model, failure) = await datasource.generate(
        track: 'Mobile Development',
        skill: 'Flutter',
        lessonIndex: 0,
        experienceLevel: 'beginner',
      );

      expect(model, isNull);
      expect(failure, isA<NetworkFailure>());
    });
  });
}
