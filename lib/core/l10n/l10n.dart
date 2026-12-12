import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import '../money/money.dart';

export '../../l10n/app_localizations.dart';

/// Locale-aware display helpers. Stored values never depend on the locale:
/// these only change how numbers, money and dates are shown.
extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  String get _localeName => l10n.localeName;

  /// `1,250.50 EGP` in English, `١٬٢٥٠٫٥٠ ج.م` in Arabic.
  String money(int piasters) => l10n.amountWithCurrency(
    localizeDigits(Money.format(piasters), _localeName),
  );

  /// A whole number in the locale's digits.
  String number(int n) => localizeDigits(n.toString(), _localeName);

  /// A date such as `20 Dec 2026` or `٢٠ ديسمبر ٢٠٢٦`.
  String date(DateTime d) =>
      localizeDigits(DateFormat.yMMMd(_localeName).format(d), _localeName);

  /// A month such as `Dec 2026`.
  String monthYear(DateTime d) =>
      localizeDigits(DateFormat.yMMM(_localeName).format(d), _localeName);
}

/// Swaps Western digits and separators for Arabic-Indic ones when the
/// locale is Arabic; other locales are returned unchanged.
String localizeDigits(String text, String localeName) {
  if (!localeName.startsWith('ar')) return text;
  const arabicIndic = '٠١٢٣٤٥٦٧٨٩';
  final buffer = StringBuffer();
  for (final unit in text.codeUnits) {
    if (unit >= 0x30 && unit <= 0x39) {
      buffer.write(arabicIndic[unit - 0x30]);
    } else if (unit == 0x2C) {
      buffer.write('٬');
    } else if (unit == 0x2E) {
      buffer.write('٫');
    } else {
      buffer.writeCharCode(unit);
    }
  }
  return buffer.toString();
}
