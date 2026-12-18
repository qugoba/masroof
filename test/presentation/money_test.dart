import 'package:flutter_test/flutter_test.dart';
import 'package:masroof/presentation/common/money.dart';

void main() {
  group('parseAmountToCents', () {
    const valid = {
      '12': 1200,
      '12.5': 1250,
      '12.05': 1205,
      '0.99': 99,
      ' 7,25 ': 725,
    };
    valid.forEach((input, cents) {
      test('"$input" -> $cents', () {
        expect(parseAmountToCents(input), cents);
      });
    });

    for (final input in ['', 'abc', '1.234', '-5']) {
      test('"$input" -> null', () {
        expect(parseAmountToCents(input), isNull);
      });
    }
  });

  test('formatCents adds thousands separators and two decimals', () {
    expect(formatCents(123450), '₪ 1,234.50');
    expect(formatCents(5), '₪ 0.05');
    expect(formatCents(100000000), '₪ 1,000,000.00');
  });

  test('formatDate', () {
    expect(formatDate(DateTime(2026, 12, 18)), '18 Dec 2026');
  });

  test('formatMonth', () {
    expect(formatMonth(DateTime(2026, 12)), 'December 2026');
  });
}
