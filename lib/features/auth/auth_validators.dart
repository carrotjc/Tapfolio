/// Form checks shared by the login and register screens.
/// Each one returns an error message, or `null` when the value is OK.
library;

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Enter your email.';
  if (!_emailPattern.hasMatch(email)) return 'Enter a valid email address.';
  return null;
}

/// Login only checks the password is not empty.
String? validateLoginPassword(String? value) {
  if (value == null || value.isEmpty) return 'Enter your password.';
  return null;
}

/// Register also checks the length (Firebase needs at least 6 characters).
String? validateNewPassword(String? value) {
  if (value == null || value.isEmpty) return 'Enter a password.';
  if (value.length < 6) return 'Use at least 6 characters.';
  return null;
}
