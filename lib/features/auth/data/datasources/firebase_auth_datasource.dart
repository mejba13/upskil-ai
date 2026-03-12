import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:upskil_ai/core/error/failures.dart';
import 'package:upskil_ai/features/auth/data/models/user_model.dart';

class FirebaseAuthDataSource {
  FirebaseAuthDataSource({
    required FirebaseAuth firebaseAuth,
    required FirebaseFirestore firestore,
    required GoogleSignIn googleSignIn,
  })  : _auth = firebaseAuth,
        _firestore = firestore,
        _googleSignIn = googleSignIn;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn;

  Stream<UserModel?> get authStateChanges => _auth.authStateChanges().asyncMap(
        (user) async {
          if (user == null) return null;
          return _fetchOrCreateUserDoc(user);
        },
      );

  Future<(UserModel?, Failure?)> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return (await _fetchOrCreateUserDoc(cred.user!), null);
    } on FirebaseAuthException catch (e) {
      return (null, AuthFailure(e.code));
    } catch (e) {
      return (null, UnknownFailure(e.toString()));
    }
  }

  Future<(UserModel?, Failure?)> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (displayName != null) {
        await cred.user!.updateDisplayName(displayName);
        await cred.user!.reload();
      }
      return (await _fetchOrCreateUserDoc(cred.user!), null);
    } on FirebaseAuthException catch (e) {
      return (null, AuthFailure(e.code));
    } catch (e) {
      return (null, UnknownFailure(e.toString()));
    }
  }

  Future<(UserModel?, Failure?)> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return (null, const AuthFailure('cancelled'));
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final cred = await _auth.signInWithCredential(credential);
      return (await _fetchOrCreateUserDoc(cred.user!), null);
    } on FirebaseAuthException catch (e) {
      return (null, AuthFailure(e.code));
    } catch (e) {
      return (null, UnknownFailure(e.toString()));
    }
  }

  // Apple and GitHub use OAuthProvider — stub for non-iOS/web builds
  Future<(UserModel?, Failure?)> signInWithApple() async {
    try {
      final provider = OAuthProvider('apple.com')
        ..addScope('email')
        ..addScope('name');
      final cred = await _auth.signInWithProvider(provider);
      return (await _fetchOrCreateUserDoc(cred.user!), null);
    } on FirebaseAuthException catch (e) {
      return (null, AuthFailure(e.code));
    } catch (e) {
      return (null, UnknownFailure(e.toString()));
    }
  }

  Future<(UserModel?, Failure?)> signInWithGitHub() async {
    try {
      final provider = GithubAuthProvider()..addScope('user:email');
      final cred = await _auth.signInWithProvider(provider);
      return (await _fetchOrCreateUserDoc(cred.user!), null);
    } on FirebaseAuthException catch (e) {
      return (null, AuthFailure(e.code));
    } catch (e) {
      return (null, UnknownFailure(e.toString()));
    }
  }

  Future<Failure?> signOut() async {
    try {
      await Future.wait([_auth.signOut(), _googleSignIn.signOut()]);
      return null;
    } catch (e) {
      return UnknownFailure(e.toString());
    }
  }

  Future<Failure?> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return null;
    } on FirebaseAuthException catch (e) {
      return AuthFailure(e.code);
    } catch (e) {
      return UnknownFailure(e.toString());
    }
  }

  Future<UserModel?> fetchCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    return _fetchOrCreateUserDoc(user);
  }

  Future<UserModel> _fetchOrCreateUserDoc(User firebaseUser) async {
    final docRef = _firestore.collection('users').doc(firebaseUser.uid);
    final snap = await docRef.get();
    if (snap.exists) {
      return UserModel.fromMap(snap.data()!);
    }
    final model = UserModel(
      uid: firebaseUser.uid,
      email: firebaseUser.email ?? '',
      displayName: firebaseUser.displayName,
      photoUrl: firebaseUser.photoURL,
      isEmailVerified: firebaseUser.emailVerified,
      isOnboardingComplete: false,
      createdAt: DateTime.now(),
    );
    await docRef.set(model.toMap());
    return model;
  }
}
