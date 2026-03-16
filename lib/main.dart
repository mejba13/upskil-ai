import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upskil_ai/core/providers/firestore_provider.dart';
import 'package:upskil_ai/core/router/app_router.dart';
import 'package:upskil_ai/core/theme/app_theme.dart';
import 'package:upskil_ai/features/auth/data/repositories/stub_auth_repository.dart';
import 'package:upskil_ai/features/auth/presentation/notifiers/auth_notifier.dart';

// ═══════════════════════════════════════════════════════════════════
// FIREBASE PRODUCTION main() — uncomment after `flutterfire configure`
// ═══════════════════════════════════════════════════════════════════
// import 'package:firebase_core/firebase_core.dart';
// import 'firebase_options.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:google_sign_in/google_sign_in.dart';
// import 'package:upskil_ai/core/network/openai_client.dart';
// import 'package:upskil_ai/features/auth/data/datasources/firebase_auth_datasource.dart';
// import 'package:upskil_ai/features/auth/data/repositories/auth_repository_impl.dart';
// import 'package:upskil_ai/features/auth/domain/repositories/auth_repository.dart';
// import 'package:upskil_ai/features/lessons/data/datasources/firestore_lesson_cache.dart';
// import 'package:upskil_ai/features/lessons/data/datasources/openai_lesson_datasource.dart';
// import 'package:upskil_ai/features/lessons/data/repositories/lesson_repository_impl.dart';
// import 'package:upskil_ai/features/lessons/domain/repositories/lesson_repository.dart';
//
// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
//
//   final firestore = FirebaseFirestore.instance;
//   final openAIClient = buildOpenAIClient();
//
//   runApp(
//     ProviderScope(
//       overrides: [
//         firestoreProvider.overrideWithValue(firestore),
//         openAIClientProvider.overrideWithValue(openAIClient),
//         lessonRepositoryProvider.overrideWithValue(
//           LessonRepositoryImpl(
//             openaiDatasource: OpenAILessonDatasource(openAIClient),
//             firestoreCache: FirestoreLessonCache(firestore),
//             firestore: firestore,
//           ),
//         ),
//         authRepositoryProvider.overrideWithValue(
//           AuthRepositoryImpl(
//             FirebaseAuthDataSource(
//               firebaseAuth: FirebaseAuth.instance,
//               firestore: firestore,
//               googleSignIn: GoogleSignIn(),
//             ),
//           ),
//         ),
//       ],
//       child: const UpSkilApp(),
//     ),
//   );
// }

/// Demo credentials:
///   Email: demo@upskil.ai
///   Password: (anything)
///
/// Or tap any social login button, or sign up with any email.
/// All logins skip onboarding and go straight to the dashboard.
void main() {
  final fakeFirestore = FakeFirebaseFirestore();
  final stubAuthRepo = StubAuthRepository(firestore: fakeFirestore);

  // Pre-seed demo user data in FakeFirestore
  _seedDemoData(fakeFirestore);

  runApp(
    ProviderScope(
      overrides: [
        firestoreProvider.overrideWithValue(fakeFirestore),
        authRepositoryProvider.overrideWithValue(stubAuthRepo),
      ],
      child: const UpSkilApp(),
    ),
  );
}

/// Seeds FakeFirestore with realistic demo user profiles so the
/// Home, Learn, and Profile screens have data to display.
void _seedDemoData(FakeFirebaseFirestore firestore) {
  // The StubAuthRepository generates uid as 'stub_${email.hashCode}'.
  // Pre-compute UIDs for common demo logins.
  final demoUids = [
    'stub_${'demo@upskil.ai'.hashCode}',
    'stub_${'demo@google.com'.hashCode}',
    'stub_${'demo@apple.com'.hashCode}',
    'stub_${'demo@github.com'.hashCode}',
  ];

  final demoProfile = <String, dynamic>{
    'displayName': 'Mejba Ahmed',
    'email': 'demo@upskil.ai',
    'isOnboardingComplete': true,
    'track': 'Mobile Development',
    'selectedCareerTrack': 'Mobile Development',
    'selectedSkills': ['Flutter', 'React Native', 'iOS (Swift)'],
    'experienceLevel': 'intermediate',
    'learningGoal': 'promotion',
    'xp': 1250,
    'streakDays': 12,
    'completedLessons': [
      'mobile_development_flutter_0',
      'mobile_development_react_native_0',
    ],
    'completedLessonIds': [
      'mobile_development_flutter_0',
      'mobile_development_react_native_0',
    ],
  };

  for (final uid in demoUids) {
    firestore.collection('users').doc(uid).set(demoProfile);
  }
}

class UpSkilApp extends ConsumerWidget {
  const UpSkilApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'Upskil AI',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
