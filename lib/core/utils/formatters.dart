/// Formats a plain number as "1,234,567" (no decimals, comma-separated,
/// no currency prefix). Used for quantities / counts.
String formatNumber(num value) {
  final rounded = value.round();
  final isNegative = rounded < 0;
  final digits = rounded.abs().toString();

  final buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    final posFromEnd = digits.length - i;
    buffer.write(digits[i]);
    if (posFromEnd > 1 && (posFromEnd - 1) % 3 == 0) {
      buffer.write(',');
    }
  }

  return "${isNegative ? '-' : ''}$buffer";
}

/// Formats a number as "Rs. 1,234,567" (no decimals, comma-separated).
String formatRupees(num value) {
  return "Rs. ${formatNumber(value)}";
}
