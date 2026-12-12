import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/core/money/money.dart';

void main() {
  group('Money.tryParse', () {
    test('whole pounds', () => expect(Money.tryParse('1250'), 125000));
    test('grouping and decimals', () {
      expect(Money.tryParse('1,250.5'), 125050);
      expect(Money.tryParse('0.05'), 5);
      expect(Money.tryParse(' 12. '), 1200);
    });
    test(
      'Arabic-Indic digits',
      () => expect(Money.tryParse('١٢٥٠٫٥٠'), 125050),
    );
    test('rejects bad input', () {
      expect(Money.tryParse(''), isNull);
      expect(Money.tryParse('abc'), isNull);
      expect(Money.tryParse('1.234'), isNull);
      expect(Money.tryParse('-5'), isNull);
    });
  });

  test('Money.format', () {
    expect(Money.format(125000), '1,250');
    expect(Money.format(125050), '1,250.50');
    expect(Money.format(5), '0.05');
    expect(Money.format(-100000000), '-1,000,000');
    expect(Money.formatWithCurrency(1000), '10 EGP');
  });
}
