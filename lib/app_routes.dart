import 'package:flutter/material.dart';

import 'features/auth/auth_gate.dart';
import 'features/auth/register_screen.dart';
import 'features/card/card_model.dart';
import 'features/card/portfolio_form_screen.dart';
import 'features/card/portfolio_view_screen.dart';
import 'features/nfc/scan_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/splash/startup_splash.dart';
import 'theme/app_background.dart';

/// All named routes in one place.
/// Login and Home have no route of their own: AuthGate shows the right one.
class AppRoutes {
  static const home = '/';
  static const register = '/register';

  /// arguments: a CardModel to edit, or nothing to create a new one.
  static const portfolioForm = '/portfolio/form';

  /// arguments: the CardModel to show (required).
  static const portfolioView = '/portfolio/view';

  static const scan = '/scan';
  static const settings = '/settings';

  /// Every screen, wrapped in the brand background (black + drifting blue glows).
  /// Scaffolds are transparent in the theme, so the glow shows through.
  static Map<String, WidgetBuilder> get routes => {
    for (final MapEntry(key: name, value: build) in _screens.entries)
      name: (context) => AppBackground(child: build(context)),
  };

  static Map<String, WidgetBuilder> get _screens => {
    // The first screen plays the startup animation once, on top of AuthGate.
    home: (_) => const StartupSplash(child: AuthGate()),
    register: (_) => const RegisterScreen(),
    scan: (_) => const ScanScreen(),
    settings: (_) => const SettingsScreen(),
    portfolioForm: (context) {
      // Read the data that was passed with pushNamed(..., arguments: card).
      // Anything that is not a CardModel = create a new portfolio.
      final arguments = ModalRoute.of(context)?.settings.arguments;
      return PortfolioFormScreen(
        card: arguments is CardModel ? arguments : null,
      );
    },
    portfolioView: (context) {
      // This screen needs a portfolio. Without one, show "not found"
      // instead of crashing.
      final arguments = ModalRoute.of(context)?.settings.arguments;
      return arguments is CardModel
          ? PortfolioViewScreen(card: arguments)
          : const NotFoundScreen(message: 'Portfolio not found');
    },
  };

  /// Used by MaterialApp for a route name that is not in [routes].
  static Route<void> unknownRoute(RouteSettings settings) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => const AppBackground(child: NotFoundScreen()),
    );
  }
}

/// A simple "not found" page with a back arrow.
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key, this.message = 'Page not found'});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(message, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}
