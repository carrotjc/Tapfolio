import 'dart:async';

import '../card/fake_card_repository.dart';
import 'auth_service.dart';

/// Pretend login for the UI-first phase. Accounts live in memory only,
/// so new accounts disappear when the app restarts.
class FakeAuthService implements AuthService {
  /// Demo account. It owns the sample portfolios in [FakeCardRepository].
  static const demoEmail = FakeCardRepository.currentUserEmail;
  static const demoPassword = 'password123';

  static const _fakeDelay = Duration(milliseconds: 500);

  // email -> password, and email -> user id
  final Map<String, String> _passwords = {demoEmail: demoPassword};
  final Map<String, String> _userIds = {
    demoEmail: FakeCardRepository.currentUserId,
  };
  int _nextUserNumber = 3; // fake-user-1 and fake-user-2 are already used

  AppUser? _currentUser;
  final _changes = StreamController<AppUser?>.broadcast();

  @override
  Stream<AppUser?> userChanges() async* {
    yield _currentUser; // who is signed in right now
    yield* _changes.stream; // then every later change
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    await Future<void>.delayed(_fakeDelay);
    final key = email.trim().toLowerCase();
    if (_passwords[key] != password) {
      throw const AuthException('Email or password is incorrect.');
    }
    _setUser(AppUser(id: _userIds[key]!, email: key));
  }

  @override
  Future<void> createAccount({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(_fakeDelay);
    final key = email.trim().toLowerCase();
    if (_passwords.containsKey(key)) {
      throw const AuthException('An account already uses that email.');
    }
    if (password.length < 6) {
      throw const AuthException(
        'Choose a password with at least 6 characters.',
      );
    }
    _passwords[key] = password;
    _userIds[key] = 'fake-user-${_nextUserNumber++}';
    _setUser(AppUser(id: _userIds[key]!, email: key));
  }

  @override
  Future<void> signOut() async {
    await Future<void>.delayed(_fakeDelay);
    _setUser(null);
  }

  /// Demo mode: no email is really sent. It only checks the account exists.
  @override
  Future<void> sendPasswordReset({required String email}) async {
    await Future<void>.delayed(_fakeDelay);
    if (!_passwords.containsKey(email.trim().toLowerCase())) {
      throw const AuthException('No account uses that email.');
    }
  }

  void _setUser(AppUser? user) {
    _currentUser = user;
    _changes.add(user);
  }
}
