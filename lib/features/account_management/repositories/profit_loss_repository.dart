import '../../../database/app_database.dart';
import '../calculators/profit_loss_calculator.dart';
import '../calculators/capital_pnl_calculator.dart';

/// گزارش سود و زیان تحقق‌یافته بر اساس زمان بسته‌شدن معاملات.
class ProfitLossRepository {
  Future<Map<String, Object?>> getProfitLossSummary({DateTime? now, Map<String, double> livePrices = const {}}) async {
    final db = await AppDatabase.instance.database;
    final trades = await db.query(
      'trades',
      columns: [
        'trade_status',
        'trade_direction',
        'volume_amount',
        'fee_per_hundred',
        'entry_price',
        'exit_price',
        'final_pnl',
        'exit_time',
      ],
      where: 'trade_status = ? AND exit_time IS NOT NULL',
      whereArgs: ['closed'],
    );

    final openTrades = await db.query(
      'trades',
      columns: ['asset_symbol', 'trade_direction', 'volume_amount', 'fee_per_hundred', 'entry_price'],
      where: 'trade_status = ?',
      whereArgs: ['open'],
    );
    final openSymbols = openTrades
        .map((row) => row['asset_symbol']?.toString().trim().toUpperCase() ?? '')
        .where((symbol) => symbol.isNotEmpty)
        .toSet();
    final missingSymbols = openSymbols
        .where((symbol) => !(livePrices[symbol] != null && livePrices[symbol]! > 0))
        .toList()
      ..sort();
    final floatingPnl = missingSymbols.isEmpty
        ? CapitalPnlCalculator.floatingPnl(openTrades, livePrices)
        : null;

    final current = now ?? DateTime.now();
    final todayStart = DateTime(current.year, current.month, current.day);
    final weekStart =
        todayStart.subtract(Duration(days: todayStart.weekday - 1));
    final monthStart = DateTime(current.year, current.month, 1);
    final tomorrow = todayStart.add(const Duration(days: 1));
    final nextWeek = weekStart.add(const Duration(days: 7));
    final nextMonth = DateTime(current.year, current.month + 1, 1);

    final result = <String, Object?>{
      'today_profit': 0,
      'today_loss': 0,
      'today_net': 0,
      'week_profit': 0,
      'week_loss': 0,
      'week_net': 0,
      'month_profit': 0,
      'month_loss': 0,
      'month_net': 0,
      'total_profit': 0,
      'total_loss': 0,
      'total_net': 0,
      'closed_trade_count': trades.length.toDouble(),
      'floating_pnl': floatingPnl,
      'open_trade_count': openTrades.length.toDouble(),
      'missing_symbols': missingSymbols,
      'price_fresh': missingSymbols.isEmpty,
    };

    for (final trade in trades) {
      final pnl = ProfitLossCalculator.closedTradePnl(trade);
      final exitTime =
          DateTime.tryParse(trade['exit_time']?.toString() ?? '');
      _add(result, 'total', pnl);
      if (exitTime == null) continue;
      if (!exitTime.isBefore(todayStart) && exitTime.isBefore(tomorrow)) {
        _add(result, 'today', pnl);
      }
      if (!exitTime.isBefore(weekStart) && exitTime.isBefore(nextWeek)) {
        _add(result, 'week', pnl);
      }
      if (!exitTime.isBefore(monthStart) && exitTime.isBefore(nextMonth)) {
        _add(result, 'month', pnl);
      }
    }
    return result;
  }

  void _add(Map<String, Object?> values, String prefix, double pnl) {
    values['${prefix}_net'] = ((values['${prefix}_net'] as num?)?.toDouble() ?? 0) + pnl;
    if (pnl > 0) {
      values['${prefix}_profit'] = ((values['${prefix}_profit'] as num?)?.toDouble() ?? 0) + pnl;
    } else if (pnl < 0) {
      values['${prefix}_loss'] = ((values['${prefix}_loss'] as num?)?.toDouble() ?? 0) + pnl.abs();
    }
  }
}
