/// The logged-in user, in the simple form the screens need.
/// Screens use this instead of Firebase's `User`, so they work in fake mode too.
class AppUser {
  const AppUser({required this.id, required this.email});

  final String id;
  final String email;
}

/// An auth error that already has a friendly message for the user.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// What every auth service must be able to do.
///
/// There are two versions:
/// - `FakeAuthService`: in memory, for the UI-first phase (runs in Chrome).
/// - `FirebaseAuthService`: real Firebase Auth.
/// The provider picks one using `useFakeData`, and the screens never know
/// which one is running.
abstract class AuthService {
  /// Sends the current user right away, then again after every
  /// sign in / sign out. `null` means nobody is signed in.
  Stream<AppUser?> userChanges();

  /// Throws [AuthException] if the email or password is wrong.
  Future<void> signIn({required String email, required String password});

  /// Creates the account and signs the user in.
  /// Throws [AuthException] if the email is already used.
  Future<void> createAccount({required String email, required String password});

  Future<void> signOut();

  /// Sends a "reset your password" email to [email].
  /// Throws [AuthException] if no account uses that email.
  Future<void> sendPasswordReset({required String email});
}
