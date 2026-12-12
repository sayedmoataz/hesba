/// Money helpers. All amounts are stored as whole piasters (1 EGP = 100
/// piasters) in an `int`, so no floating point ever touches a balance.
abstract final class Money {
  static const int piastersPerPound = 100;

  /// Parses user input such as `1250`, `1,250.5` or `١٢٥٠٫٥٠` into piasters.
  /// Returns null when the text is not a valid non-negative amount with at
  /// most two decimal places.
  static int? tryParse(String input) {
    var text = _normalizeDigits(input.trim())
        .replaceAll(',', '')
        .replaceAll(' ', '');
    if (text.isEmpty) return null;
    final match = RegExp(r'^(\d+)(?:\.(\d{0,2}))?$').firstMatch(text);
    if (match == null) return null;
    final pounds = int.parse(match.group(1)!);
    final fraction = (match.group(2) ?? '').padRight(2, '0');
    return pounds * piastersPerPound + int.parse(fraction);
  }

  /// Parses a whole count such as `12` or `١٢` (not money).
  static int? tryParseWhole(String input) {
    final text = _normalizeDigits(input.trim());
    return RegExp(r'^\d{1,6}$').hasMatch(text) ? int.parse(text) : null;
  }

  /// Formats piasters as `1,250.50`. Whole amounts drop the decimals.
  static String format(int piasters) {
    final negative = piasters < 0;
    final abs = piasters.abs();
    final pounds = abs ~/ piastersPerPound;
    final rest = abs % piastersPerPound;
    final grouped = pounds.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    final body = rest == 0
        ? grouped
        : '$grouped.${rest.toString().padLeft(2, '0')}';
    return negative ? '-$body' : body;
  }

  /// Formats with the currency label, e.g. `1,250.50 EGP`.
  static String formatWithCurrency(int piasters) => '${format(piasters)} EGP';

  static String _normalizeDigits(String s) {
    const arabicIndic = '٠١٢٣٤٥٦٧٨٩';
    final buffer = StringBuffer();
    for (final rune in s.runes) {
      final char = String.fromCharCode(rune);
      final index = arabicIndic.indexOf(char);
      if (index >= 0) {
        buffer.write(index);
      } else if (char == '٫') {
        buffer.write('.');
      } else if (char == '٬') {
        buffer.write(',');
      } else {
        buffer.write(char);
      }
    }
    return buffer.toString();
  }
}
