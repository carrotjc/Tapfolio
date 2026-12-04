import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_config.dart';
import 'app_routes.dart';
import 'features/auth/auth_provider.dart';
import 'features/card/card_repository.dart';
import 'features/card/fake_card_repository.dart';
import 'features/card/firestore_card_repository.dart';
import 'features/nfc/nfc_sticker_service.dart';
import 'features/nfc/sticker_service.dart';
import 'theme/app_theme.dart';
import 'theme/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // The demo (Chrome) skips Firebase completely. On Android, Firebase reads
  // its settings from android/app/google-services.json.
  if (!useFakeData) {
    try {
      await Firebase.initializeApp();
    } catch (_) {
      // Without Firebase nothing works (no login, no data), so show a
      // friendly error screen instead of crashing.
      runApp(const StartupErrorApp());
      return;
    }
  }

  // Load the saved theme choice (dark / light / system) before the first
  // frame, so the app never flashes the wrong theme.
  // If the phone's storage cannot be read, the app still opens: it just uses
  // the default theme and does not remember the choice.
  SharedPreferences? prefs;
  try {
    prefs = await SharedPreferences.getInstance();
  } catch (_) {
    prefs = null;
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeController(prefs: prefs)),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        // Registered as the general types, so screens ask for
        // CardRepository / StickerService and never know which one runs.
        ChangeNotifierProvider<CardRepository>(
          create: (_) =>
              useFakeData ? FakeCardRepository() : FirestoreCardRepository(),
        ),
        Provider<StickerService>(
          create: (_) =>
              useFakeData ? PretendStickerService() : NfcStickerService(),
        ),
      ],
      child: const TapfolioApp(),
    ),
  );
}

class TapfolioApp extends StatelessWidget {
  const TapfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Rebuilds when the user picks another theme in Settings.
    final themeMode = context.watch<ThemeController>().mode;

    return MaterialApp(
      title: 'Tapfolio',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode, // dark by default
      initialRoute: AppRoutes.home,
      routes: AppRoutes.routes,
      // A route name that does not exist shows a "not found" page instead
      // of crashing.
      onUnknownRoute: AppRoutes.unknownRoute,
    );
  }
}

/// Shown only when Firebase could not start (e.g. no internet on the very
/// first start, or a broken Firebase setup).
class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Tapfolio could not start. Check your internet connection, '
              'then close and open the app again.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
