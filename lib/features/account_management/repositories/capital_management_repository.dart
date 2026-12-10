import '../../../database/app_database.dart';
import '../calculators/capital_pnl_calculator.dart';

/// محاسبات سرمایه بر اساس همان منطق صفحه داشبورد Portfo_asli.
class CapitalManagementRepository {
  Future<Map<String, double>> getCapitalSummary() async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query(
      'trades',
      columns: [
        'trade_direction',
        'trade_status',
        'volume_amount',
        'fee_per_hundred',
        'entry_price',
        'exit_price',
      ],
      where: 'trade_status = ?',
      whereArgs: ['closed'],
    );

    var realizedPnl = 0.0;
    var totalProfit = 0.0;
    var totalLoss = 0.0;

    for (final row in rows) {
      // Keep closed-trade accounting identical to HomePage._tradeFinalPnl.
      if (row['exit_price'] == null) continue;
      final netPnl = CapitalPnlCalculator.netPnl(
        direction: row['trade_direction']?.toString() ?? 'long',
        entryPrice: _number(row['entry_price']),
        exitPrice: _number(row['exit_price']),
        volume: _number(row['volume_amount']),
        feePerHundred: _number(row['fee_per_hundred']),
      );

      realizedPnl += netPnl;
      if (netPnl > 0) {
        totalProfit += netPnl;
      } else if (netPnl < 0) {
        totalLoss += netPnl.abs();
      }
    }

    final accountRows = await db.query('account_info', limit: 1);
    final initialBalance = accountRows.isEmpty
        ? 0.0
        : _number(accountRows.first['initial_balance']);

    return {
      'initial_balance': initialBalance,
      'realized_pnl': realizedPnl,
      'current_balance': initialBalance + realizedPnl,
      'total_profit': totalProfit,
      'total_loss': totalLoss,
      'closed_trade_count': rows.length.toDouble(),
    };
  }

  double _number(Object? value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }
}
