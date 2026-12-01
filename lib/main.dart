import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_config.dart';
import 'app_routes.dart';
import 'features/auth/auth_provider.dart';
import 'features/card/card_repository.dart';
import 'features/card/fake_card_repository.dart';
import 'theme/app_theme.dart';
import 'theme/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // In the UI-first phase we skip Firebase completely, so the app can run in
  // Chrome without any Firebase web settings.
  if (!useFakeData) {
    await Firebase.initializeApp();
  }

  // Load the saved theme choice (dark / light / system) before the first
  // frame, so the app never flashes the wrong theme.
  final prefs = await SharedPreferences.getInstance();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeController(prefs: prefs)),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        // Registered as the general type, so screens ask for CardRepository.
        ChangeNotifierProvider<CardRepository>(
          create: (_) => FakeCardRepository(),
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
    );
  }
}
