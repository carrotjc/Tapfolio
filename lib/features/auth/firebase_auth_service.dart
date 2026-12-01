import 'package:firebase_auth/firebase_auth.dart';

import 'auth_service.dart';

/// Real Firebase Auth (email + password). Not used while `useFakeData` is true.
class FirebaseAuthService implements AuthService {
  FirebaseAuth get _auth => FirebaseAuth.instance;

  @override
  Stream<AppUser?> userChanges() {
    return _auth.authStateChanges().map(
      (user) =>
          user == null ? null : AppUser(id: user.uid, email: user.email ?? ''),
    );
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (error) {
      throw AuthException(_messageFor(error));
    }
  }

  @override
  Future<void> createAccount({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (error) {
      throw AuthException(_messageFor(error));
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on FirebaseAuthException catch (error) {
      throw AuthException(_messageFor(error));
    }
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (error) {
      throw AuthException(_messageFor(error));
    }
  }

  /// Turns Firebase error codes into messages a normal user understands.
  String _messageFor(FirebaseAuthException error) {
    return switch (error.code) {
      'email-already-in-use' => 'An account already uses that email.',
      'user-not-found' => 'No account uses that email.',
      'invalid-credential' ||
      'wrong-password' => 'Email or password is incorrect.',
      'invalid-email' => 'Enter a valid email address.',
      'weak-password' => 'Choose a password with at least 6 characters.',
      'too-many-requests' => 'Too many attempts. Please try again later.',
      'network-request-failed' =>
        'Check your internet connection and try again.',
      _ => error.message ?? 'Something went wrong. Please try again.',
    };
  }
}
