import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Overridden in main.dart with FirebaseFirestore.instance
/// and in tests with FakeFirebaseFirestore().
final firestoreProvider = Provider<FirebaseFirestore>(
  (_) => throw UnimplementedError('firestoreProvider not wired'),
);
