import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_firebase_note_app/core/services/secure_storage_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


// ─────────────────────────────────────────────
// Providers
// ─────────────────────────────────────────────
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(ref.watch(secureStorageServiceProvider));
});

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

// ─────────────────────────────────────────────
// AuthService
// ─────────────────────────────────────────────
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final SecureStorageService _storage;

  AuthService(this._storage);

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  // ── Sign Up ────────────────────────────────
  Future<UserCredential> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    await credential.user?.updateDisplayName(name.trim());
    await credential.user?.reload();

    // Save session to secure storage
    if (credential.user != null) {
      await _storage.saveUserSession(
        uid: credential.user!.uid,
        email: credential.user!.email ?? email,
        name: name.trim(),
      );
    }

    return credential;
  }

  // ── Sign In ────────────────────────────────
  Future<UserCredential> signIn({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    // Save session to secure storage
    if (credential.user != null) {
      await _storage.saveUserSession(
        uid: credential.user!.uid,
        email: credential.user!.email ?? email,
        name: credential.user!.displayName,
      );



    }

    return credential;
  }

  // ── Sign Out ───────────────────────────────
  Future<void> signOut() async {
    await _storage.clearSession();
    await _auth.signOut();
  }



  // ── Error Messages ─────────────────────────
  String getErrorMessage(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Check your connection.';
      case 'user-disabled':
        return 'This account has been disabled.';
      default:
        return 'An error occurred. Please try again.';
    }
  }
}