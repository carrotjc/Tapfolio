/// Small text helpers used by the dashboard and the read-only view.
library;

/// "Alex Rivera" -> "AR", "Jamie" -> "J".
String initials(String fullName) {
  final words = fullName.trim().split(RegExp(r'\s+'));
  final letters = words.where((w) => w.isNotEmpty).take(2).map((w) => w[0]);
  final result = letters.join().toUpperCase();
  return result.isEmpty ? '?' : result;
}

/// 2026-11-02 -> "2 Nov 2026". Written by hand so we don't need a package.
String formatDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

/// "IT Student · Sample University" (skips the empty parts).
String titleLine(String title, String organization) {
  return [title, organization].where((p) => p.isNotEmpty).join(' · ');
}
