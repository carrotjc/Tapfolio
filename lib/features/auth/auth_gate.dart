import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../home/home_screen.dart';
import 'auth_provider.dart';
import 'login_screen.dart';

/// The first screen. Decides what to show based on who is signed in:
/// nobody -> Login, someone -> Home. Because it *watches* AuthProvider,
/// it switches automatically after sign in and sign out.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (!auth.isReady) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (auth.hasError) {
      return const Scaffold(
        body: Center(child: Text('Could not check your sign-in status.')),
      );
    }
    return auth.user == null ? const LoginScreen() : const HomeScreen();
  }
}
