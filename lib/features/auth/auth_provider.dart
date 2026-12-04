import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../app_config.dart';
import 'auth_service.dart';
import 'fake_auth_service.dart';
import 'firebase_auth_service.dart';

/// Holds "who is signed in" for the whole app.
///
/// Screens read it with `context.watch<AuthProvider>()` and rebuild
/// automatically when the user signs in or out.
class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthService? authService})
    : _authService =
          authService ??
          (useFakeData ? FakeAuthService() : FirebaseAuthService()) {
    _listen();
  }

  /// Listen for sign in / sign out for as long as the app runs.
  void _listen() {
    _subscription = _authService.userChanges().listen(
      (user) {
        _user = user;
        _isReady = true;
        _hasError = false;
        notifyListeners();
      },
      onError: (Object _) {
        _isReady = true;
        _hasError = true;
        notifyListeners();
      },
    );
  }

  /// "Try again" after the sign-in status could not be checked:
  /// stop the old listener and start a new one.
  void retry() {
    _subscription.cancel();
    _isReady = false;
    _hasError = false;
    notifyListeners();
    _listen();
  }

  final AuthService _authService;
  late StreamSubscription<AppUser?> _subscription;

  AppUser? _user;
  bool _isReady = false; // false until we know if someone is signed in
  bool _hasError = false;
  bool _isLoading = false; // true while a button action is running

  AppUser? get user => _user;
  bool get isReady => _isReady;
  bool get hasError => _hasError;
  bool get isLoading => _isLoading;

  /// True when the fake (demo) login is used. Login shows the demo account.
  bool get isDemo => _authService is FakeAuthService;

  Future<void> signIn({required String email, required String password}) {
    return _run(() => _authService.signIn(email: email, password: password));
  }

  Future<void> createAccount({
    required String email,
    required String password,
  }) {
    return _run(
      () => _authService.createAccount(email: email, password: password),
    );
  }

  Future<void> signOut() => _run(_authService.signOut);

  Future<void> sendPasswordReset({required String email}) {
    return _run(() => _authService.sendPasswordReset(email: email));
  }

  /// Turns [isLoading] on while [action] runs, so buttons can be disabled.
  /// Errors are passed on to the screen, which shows them in a SnackBar.
  Future<void> _run(Future<void> Function() action) async {
    _isLoading = true;
    notifyListeners();
    try {
      await action();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
