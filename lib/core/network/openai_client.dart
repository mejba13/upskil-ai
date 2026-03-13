// lib/core/network/openai_client.dart
import 'package:dio/dio.dart';
import 'package:dio_smart_retry/dio_smart_retry.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

/// Factory — used in main.dart override only. Never called directly.
Dio buildOpenAIClient() {
  const apiKey = String.fromEnvironment('OPENAI_API_KEY');
  assert(apiKey.isNotEmpty, 'OPENAI_API_KEY must be passed via --dart-define=OPENAI_API_KEY=sk-...');

  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.openai.com/v1/',
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Authorization': 'Bearer $apiKey',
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
