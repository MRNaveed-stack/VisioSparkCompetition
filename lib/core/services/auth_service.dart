import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Safe Firebase Auth Instance Provider (graceful if Firebase is not yet initialized)
final firebaseAuthProvider = Provider<FirebaseAuth?>((ref) {
  try {
    return FirebaseAuth.instance;
  } catch (_) {
    return null;
  }
});

// Stream of Firebase Auth State Changes
final authStateProvider = StreamProvider<User?>((ref) {
  final auth = ref.watch(firebaseAuthProvider);
  if (auth == null) {
    return Stream.value(null);
  }
  return auth.authStateChanges();
});

// Auth Service Class
class AuthService {
  final FirebaseAuth? _auth;

  AuthService(this._auth);

  User? get currentUser => _auth?.currentUser;

  bool get isAuthenticated => _auth?.currentUser != null;

  String? get currentUid => _auth?.currentUser?.uid;

  String? get currentEmail => _auth?.currentUser?.email;

  // Sign In Admin with Email & Password
  Future<UserCredential?> signInAdmin({
    required String email,
    required String password,
  }) async {
    if (_auth == null) {
      throw Exception(
        'Firebase Auth is currently running in offline mock mode.',
      );
    }
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return credential;
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapAuthError(e.code));
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // Create Admin Account (for setup or registration)
  Future<UserCredential?> registerAdmin({
    required String email,
    required String password,
  }) async {
    if (_auth == null) {
      throw Exception(
        'Firebase Auth is currently running in offline mock mode.',
      );
    }
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return credential;
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapAuthError(e.code));
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // Sign Out Admin
  Future<void> signOut() async {
    await _auth?.signOut();
  }

  String _mapAuthError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No registered admin found with this email.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid admin password. Please try again.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This admin account has been disabled.';
      case 'email-already-in-use':
        return 'An admin account with this email already exists.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      default:
        return 'Authentication error: $code';
    }
  }
}

final authServiceProvider = Provider<AuthService>((ref) {
  final auth = ref.watch(firebaseAuthProvider);
  return AuthService(auth);
});
