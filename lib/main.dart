import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upskil_ai/core/router/app_router.dart';
import 'package:upskil_ai/core/theme/app_theme.dart';

// MANUAL STEP REQUIRED before running on device:
// 1. Create a Firebase project at https://console.firebase.google.com
// 2. Enable Email/Password, Google, Apple, GitHub in Authentication
// 3. Create a Firestore database (rules: authenticated users read/write own doc)
// 4. Run: flutterfire configure
// 5. Uncomment the Firebase imports and init call below, then replace the
//    authRepositoryProvider override with the real Firebase-backed impl.
//
// import 'package:firebase_core/firebase_core.dart';
// import 'firebase_options.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:google_sign_in/google_sign_in.dart';
// import 'package:upskil_ai/features/auth/data/datasources/firebase_auth_datasource.dart';
// import 'package:upskil_ai/features/auth/data/repositories/auth_repository_impl.dart';
// import 'package:upskil_ai/features/auth/presentation/notifiers/auth_notifier.dart';
//
// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
//   final dataSource = FirebaseAuthDataSource(
//     firebaseAuth: FirebaseAuth.instance,
//     firestore: FirebaseFirestore.instance,
//     googleSignIn: GoogleSignIn(),
//   );
//   final authRepo = AuthRepositoryImpl(dataSource);
//   runApp(
//     ProviderScope(
//       overrides: [authRepositoryProvider.overrideWithValue(authRepo)],
//       child: const UpSkilApp(),
//     ),
//   );
// }

// Sprint 3 providers to wire when Firebase is configured:
// - firestoreProvider: overrideWithValue(FirebaseFirestore.instance)
// - openAIClientProvider: overrideWithValue(buildOpenAIClient())
// - lessonRepositoryProvider: overrideWithValue(LessonRepositoryImpl(...))
void main() {
  runApp(const ProviderScope(child: UpSkilApp()));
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
