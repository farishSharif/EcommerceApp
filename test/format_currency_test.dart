import 'package:flutter_test/flutter_test.dart';
import 'package:e_commerce_app_supabase/core/functions/format_currency.dart';

void main() {
  group('formatCurrency', () {
    test('formats large number with commas', () {
      expect(formatCurrency('1000000'), '1.000.000');
    });

    test('formats small number', () {
      expect(formatCurrency('500'), '500');
    });

    test('returns "0" for null input', () {
      expect(formatCurrency(null), '0');
    });

    test('returns "0" for zero string', () {
      expect(formatCurrency('0'), '0');
    });

    test('handles non-numeric string', () {
      expect(formatCurrency('abc'), '0');
    });

    test('handles integer input', () {
      expect(formatCurrency(250000), '250.000');
    });

    test('handles double input', () {
      expect(formatCurrency(1500000.5), '1.500.001');
    });
  });
}
