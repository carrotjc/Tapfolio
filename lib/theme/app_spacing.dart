import 'package:flutter/widgets.dart';

/// The spacing scale. Use these instead of random numbers, so gaps look
/// the same on every screen.
class AppSpacing {
  AppSpacing._();

  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;

  /// Space between the screen edge and the content.
  static const screen = 24.0;

  /// Padding for a screen's scrolling list (extra room at the bottom).
  static const screenPadding = EdgeInsets.fromLTRB(screen, sm, screen, 96);
}
