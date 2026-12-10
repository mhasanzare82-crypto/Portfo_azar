import 'package:flutter_test/flutter_test.dart';
import 'package:portfo_azar/features/account_management/calculators/profit_loss_calculator.dart';

void main() {
  group('ProfitLossCalculator', () {
    test('calculates long net profit after fee', () {
      expect(ProfitLossCalculator.netPnl(direction:'long', entryPrice:100, exitPrice:110, volume:100, feePerHundred:0.1), closeTo(9.9, 0.000001));
    });
    test('calculates short net profit after fee', () {
      expect(ProfitLossCalculator.netPnl(direction:'short', entryPrice:100, exitPrice:90, volume:100, feePerHundred:0.1), closeTo(9.9, 0.000001));
    });
    test('calculates losses as positive loss magnitude in summary handled separately', () {
      expect(ProfitLossCalculator.netPnl(direction:'long', entryPrice:100, exitPrice:90, volume:100, feePerHundred:0.1), closeTo(-10.1, 0.000001));
    });
    test('prefers persisted final PnL, as source PnlCalculator does', () {
      expect(ProfitLossCalculator.closedTradePnl({'final_pnl':12.5,'exit_price':90,'entry_price':100,'trade_direction':'long','volume_amount':100,'fee_per_hundred':0.1}), 12.5);
    });
    test('falls back to recomputation when persisted PnL is zero', () {
      expect(ProfitLossCalculator.closedTradePnl({'final_pnl':0,'exit_price':110,'entry_price':100,'trade_direction':'long','volume_amount':100,'fee_per_hundred':0.1}), closeTo(9.9, 0.000001));
    });
  });
}
