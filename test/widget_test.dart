import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:upskil_ai/core/router/app_router.dart';
import 'package:upskil_ai/features/auth/domain/entities/user_entity.dart';
import 'package:upskil_ai/features/auth/domain/repositories/auth_repository.dart';
import 'package:upskil_ai/features/auth/presentation/notifiers/auth_notifier.dart';
import 'package:upskil_ai/main.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  testWidgets('UpSkilApp renders without crashing when not signed in',
      (WidgetTester tester) async {
    final mockRepo = MockAuthRepository();
    when(() => mockRepo.authStateChanges)
        .thenAnswer((_) => Stream<UserEntity?>.value(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockRepo),
          // Override router to avoid Firebase dependency
          appRouterProvider.overrideWithValue(
            GoRouter(
              routes: [
                GoRoute(
                  path: '/',
                  builder: (_, __) => const _SimplePlaceholder(),
                ),
              ],
            ),
          ),
        ],
        child: const UpSkilApp(),
      ),
    );

    await tester.pump();
    expect(find.text('Upskil AI'), findsNothing); // Just verifies no crash
  });
}

class _SimplePlaceholder extends StatelessWidget {
  const _SimplePlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('Test')));
  }
}
