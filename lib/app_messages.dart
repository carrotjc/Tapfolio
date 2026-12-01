import 'package:flutter/material.dart';

/// Adds `messenger.showMessage('...')` for short pop-up messages (SnackBars).
///
/// Flutter normally *queues* SnackBars, so a new message waits ~4 seconds
/// behind the old one. Here the old one is removed first, so the newest
/// message always shows right away.
extension ShowMessage on ScaffoldMessengerState {
  void showMessage(String text) {
    removeCurrentSnackBar();
    showSnackBar(SnackBar(content: Text(text)));
  }
}
