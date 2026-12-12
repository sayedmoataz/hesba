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

  test('Arabic day counts use the right plural form', () {
    final ar = AppLocalizationsAr();
    String days(int n) =>
        ar.dailyAllowanceInfo(n, localizeDigits('$n', 'ar'), 'X');
    expect(days(1), contains('يوم واحد'));
    expect(days(2), contains('يومين'));
    expect(days(5), contains('٥ أيام'));
    expect(days(15), contains('١٥ يوم'));
  });

  test('English day counts', () {
    final en = AppLocalizationsEn();
    expect(
      en.dailyAllowanceInfo(1, '1', '300 EGP'),
      'Daily allowance 300 EGP · 1 day until salary',
    );
    expect(
      en.uncoveredSpreadNote(3, '3', '50 EGP'),
      '50 EGP is more than your savings. It will come out of the next 3 days.',
    );
  });
}
