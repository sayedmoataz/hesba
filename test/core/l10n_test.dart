import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/core/l10n/l10n.dart';
import 'package:hesba/l10n/app_localizations_ar.dart';
import 'package:hesba/l10n/app_localizations_en.dart';

void main() {
  test('Arabic gets Arabic-Indic digits and separators', () {
    expect(localizeDigits('1,250.50', 'ar'), '١٬٢٥٠٫٥٠');
    expect(localizeDigits('-45', 'ar'), '-٤٥');
  });

  test('English keeps Western digits', () {
    expect(localizeDigits('1,250.50', 'en'), '1,250.50');
  });

  test('balance label names the start date', () {
    expect(
      AppLocalizationsEn().balanceOn('1 Dec 2026'),
      'Money you had on 1 Dec 2026',
    );
    expect(AppLocalizationsAr().balanceOn('١ ديسمبر'), contains('١ ديسمبر'));
  });
}
