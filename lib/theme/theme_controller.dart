import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Remembers which theme the user picked: dark (default), light, or
/// "system" (follow the phone's setting).
///
/// The choice is saved on the device with shared_preferences, so it stays
/// after the app restarts. MaterialApp watches this and switches instantly.
class ThemeController extends ChangeNotifier {
  /// [prefs] is where the choice is saved. Tests pass nothing, so nothing
  /// is saved and the default (dark) is used.
  ThemeController({SharedPreferences? prefs}) : _prefs = prefs {
    _mode = _fromName(prefs?.getString(_key));
  }

  static const _key = 'themeMode';

  final SharedPreferences? _prefs;
  late ThemeMode _mode;

  ThemeMode get mode => _mode;

  void setMode(ThemeMode mode) {
    if (mode == _mode) return;
    _mode = mode;
    notifyListeners();
    _save(mode);
  }

  /// Saves the choice ("dark", "light" or "system"). If saving fails, the
  /// new theme still works now; it is only forgotten after a restart.
  Future<void> _save(ThemeMode mode) async {
    try {
      await _prefs?.setString(_key, mode.name);
    } catch (_) {
      // Ignore: not worth bothering the user about.
    }
  }

  /// Unknown or missing value -> dark, the brand default.
  static ThemeMode _fromName(String? name) {
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == name,
      orElse: () => ThemeMode.dark,
    );
  }
}
