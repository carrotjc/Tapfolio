/// Form checks for the portfolio form.
/// Each one returns an error message, or `null` when the value is OK.
/// Only the full name is required; the other checks run only if filled in.
library;

import '../auth/auth_validators.dart';

const maxNameLength = 60;
const maxShortTextLength = 60; // title and organization
const maxBioLength = 200;

String? validateFullName(String? value) {
  final name = value?.trim() ?? '';
  if (name.isEmpty) return 'Enter your full name.';
  if (name.length < 2) return 'Name is too short.';
  if (name.length > maxNameLength) {
    return 'Use $maxNameLength characters or less.';
  }
  return null;
}

/// For title and organization (optional).
String? validateShortText(String? value) {
  final text = value?.trim() ?? '';
  if (text.length > maxShortTextLength) {
    return 'Use $maxShortTextLength characters or less.';
  }
  return null;
}

/// Optional email: empty is fine, otherwise reuse the login email check.
String? validateOptionalEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return null;
  return validateEmail(email);
}

final _phoneCharacters = RegExp(r'^[0-9+()\-\s]+$');

/// Optional phone: only digits, spaces, + - ( ), and 7 to 15 digits.
String? validateOptionalPhone(String? value) {
  final phone = value?.trim() ?? '';
  if (phone.isEmpty) return null;
  if (!_phoneCharacters.hasMatch(phone)) {
    return 'Use only numbers, spaces and + - ( ).';
  }
  final digitCount = phone.replaceAll(RegExp(r'[^0-9]'), '').length;
  if (digitCount < 7 || digitCount > 15) {
    return 'Enter a phone number with 7 to 15 digits.';
  }
  return null;
}

/// Adds "https://" when the user typed only "example.com".
String normalizeWebsite(String value) {
  final website = value.trim();
  if (website.isEmpty) return '';
  final lower = website.toLowerCase();
  if (lower.startsWith('http://') || lower.startsWith('https://')) {
    return website;
  }
  return 'https://$website';
}

/// Optional website: must look like a real web address, e.g. example.com.
String? validateOptionalWebsite(String? value) {
  final website = value?.trim() ?? '';
  if (website.isEmpty) return null;
  if (website.contains(' ')) return 'A web address cannot contain spaces.';
  final uri = Uri.tryParse(normalizeWebsite(website));
  if (uri == null || !uri.host.contains('.')) {
    return 'Enter a valid web address, like example.com.';
  }
  return null;
}

const maxLinkTitleLength = 30;

/// Title of an extra link, e.g. "GitHub". Required once a link is added.
String? validateLinkTitle(String? value) {
  final title = value?.trim() ?? '';
  if (title.isEmpty) return 'Give this link a title, like GitHub.';
  if (title.length > maxLinkTitleLength) {
    return 'Use $maxLinkTitleLength characters or less.';
  }
  return null;
}

/// Address of an extra link. Required once a link is added; same rules as
/// the website field.
String? validateLinkUrl(String? value) {
  final url = value?.trim() ?? '';
  if (url.isEmpty) return 'Enter the link, like github.com/yourname.';
  return validateOptionalWebsite(url);
}

String? validateBio(String? value) {
  final bio = value?.trim() ?? '';
  if (bio.length > maxBioLength) return 'Use $maxBioLength characters or less.';
  return null;
}
