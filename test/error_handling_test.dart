import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tapfolio_v1/app_routes.dart';
import 'package:tapfolio_v1/features/auth/auth_gate.dart';
import 'package:tapfolio_v1/features/auth/auth_provider.dart';
import 'package:tapfolio_v1/features/auth/auth_service.dart';
import 'package:tapfolio_v1/features/auth/login_screen.dart';
import 'package:tapfolio_v1/theme/app_theme.dart';

/// An auth service that fails on purpose, to test the error messages.
class _BrokenAuthService implements AuthService {
  /// How many times the sign-in status check should fail before it works.
  int statusFailuresLeft = 0;

  @override
  Stream<AppUser?> userChanges() {
    if (statusFailuresLeft > 0) {
      statusFailuresLeft--;
      return Stream.error(Exception('no internet'));
    }
    return Stream.value(null); // works: nobody signed in
  }

  @override
  Future<void> signIn({required String email, required String password}) {
    // Not an AuthException: an error the screen does not expect.
    throw StateError('unexpected');
  }

  @override
  Future<void> createAccount({
    required String email,
    required String password,
  }) => throw StateError('unexpected');

  @override
  Future<void> signOut() => throw StateError('unexpected');

  @override
  Future<void> sendPasswordReset({required String email}) =>
      throw StateError('unexpected');
}

Future<void> _pump(
  WidgetTester tester,
  AuthService service,
  Widget home,
) async {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  SharedPreferences.setMockInitialValues({});
  // A tall phone, so the whole login form fits without scrolling.
  tester.view.physicalSize = const Size(540, 1200) * 2;
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => AuthProvider(authService: service),
      child: MaterialApp(theme: AppTheme.dark, home: home),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('sign-in check fails -> message + Try again works', (
    tester,
  ) async {
    final service = _BrokenAuthService()..statusFailuresLeft = 1;
    await _pump(tester, service, const AuthGate());

    expect(
      find.textContaining('Could not check your sign-in status'),
      findsOneWidget,
    );

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    // The second check works: nobody is signed in, so Login shows.
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('unexpected login error shows a message, not nothing', (
    tester,
  ) async {
    await _pump(tester, _BrokenAuthService(), const LoginScreen());

    await tester.enterText(find.byType(TextFormField).at(0), 'a@b.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(
      find.text('Something went wrong. Please try again.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'portfolio page without a portfolio shows "Portfolio not found"',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          routes: {
            '/': (context) => Scaffold(
              body: TextButton(
                // Forgot to pass `arguments: card`.
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.portfolioView),
                child: const Text('open'),
              ),
            ),
            AppRoutes.portfolioView: AppRoutes.routes[AppRoutes.portfolioView]!,
          },
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Portfolio not found'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('unknown page name shows "Page not found"', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        onUnknownRoute: AppRoutes.unknownRoute,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.pushNamed(context, '/no-such-page'),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Page not found'), findsOneWidget);
  });
}
