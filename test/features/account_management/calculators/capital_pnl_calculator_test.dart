import 'package:flutter_test/flutter_test.dart';
import 'package:portfo_azar/features/account_management/calculators/capital_pnl_calculator.dart';

void main() {
  group('CapitalPnlCalculator.netPnl', () {
    test('calculates a profitable long position after fee', () {
      final result = CapitalPnlCalculator.netPnl(
        direction: 'long',
        entryPrice: 100,
        exitPrice: 110,
        volume: 100,
        feePerHundred: 0.1,
      );
      expect(result, closeTo(9.9, 0.000001));
    });

    test('calculates a profitable short position after fee', () {
      final result = CapitalPnlCalculator.netPnl(
        direction: 'short',
        entryPrice: 100,
        exitPrice: 90,
        volume: 100,
        feePerHundred: 0.1,
      );
      expect(result, closeTo(9.9, 0.000001));
    });

    test('calculates a losing long position and deducts fee', () {
      final result = CapitalPnlCalculator.netPnl(
        direction: 'long',
        entryPrice: 100,
        exitPrice: 90,
        volume: 100,
        feePerHundred: 0.1,
      );
      expect(result, closeTo(-10.1, 0.000001));
    });

    test('returns zero for invalid prices or volume', () {
      expect(
        CapitalPnlCalculator.netPnl(
          direction: 'long',
          entryPrice: 0,
          exitPrice: 90,
          volume: 100,
          feePerHundred: 0.1,
        ),
        0,
      );
    });
  });
}
