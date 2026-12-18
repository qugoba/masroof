/// Hand-written formatting helpers (no `intl` package, to avoid version
/// conflicts). Money is always handled as integer cents.
library;

const currencySymbol = '₪';

final _amountPattern = RegExp(r'^\d{1,7}(\.\d{1,2})?$');

/// Parses what the user typed ("12", "12.5", "12,05") into cents.
/// Returns null when the text is not a valid positive amount.
/// `double.parse` is avoided on purpose: it can introduce rounding errors.
int? parseAmountToCents(String input) {
  final text = input.trim().replaceAll(',', '.');
  if (!_amountPattern.hasMatch(text)) return null;

  final parts = text.split('.');
  final whole = int.parse(parts[0]);
  var fraction = 0;
  if (parts.length == 2) {
    // "5" means 50 cents, "05" means 5 cents.
    fraction = int.parse(parts[1].padRight(2, '0'));
  }
  return whole * 100 + fraction;
}

/// 123450 -> "₪ 1,234.50"
String formatCents(int cents) {
  final sign = cents < 0 ? '-' : '';
  final abs = cents.abs();
  final whole = (abs ~/ 100).toString();
  final fraction = (abs % 100).toString().padLeft(2, '0');

  final buffer = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) buffer.write(',');
    buffer.write(whole[i]);
  }
  return '$currencySymbol $sign$buffer.$fraction';
}

const _monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// DateTime(2026, 12, 18) -> "18 Dec 2026"
String formatDate(DateTime d) =>
    '${d.day} ${_monthNames[d.month - 1].substring(0, 3)} ${d.year}';

/// DateTime(2026, 12) -> "December 2026"
String formatMonth(DateTime d) => '${_monthNames[d.month - 1]} ${d.year}';
