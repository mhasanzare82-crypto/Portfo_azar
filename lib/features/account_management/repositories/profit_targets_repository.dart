import '../../../database/app_database.dart';
import '../../../core/live_price_settings_store.dart';
import '../../trade_management/services/live_prices_service.dart';
import '../../trade_management/calculators/pnl_calculator.dart';
import '../../trade_management/models/trade.dart';
import '../calculators/profit_targets_calculator.dart';

class ProfitTargetsRepository {
  Future<Map<String, double>> getSummary({DateTime? now}) async {
    final db = await AppDatabase.instance.database;
    final accountRows = await db.query('account_info', limit: 1);
    final account = accountRows.isEmpty ? <String, Object?>{} : accountRows.first;
    double number(String key) {
      final value = account[key];
      if (value is num) return value.toDouble();
      return double.tryParse(value?.toString() ?? '') ?? 0;
    }

    final initialBalance = number('initial_balance');
    final dailyPercent = number('daily_target_percent');
    final weeklyPercent = number('weekly_target_percent');
    final monthlyPercent = number('monthly_target_percent');
    final current = now ?? DateTime.now();
    final todayStart = DateTime(current.year, current.month, current.day);
    final weekStart = todayStart.subtract(Duration(days: todayStart.weekday - 1));
    final monthStart = DateTime(current.year, current.month, 1);
    final tomorrow = todayStart.add(const Duration(days: 1));
    final nextWeek = weekStart.add(const Duration(days: 7));
    final nextMonth = DateTime(current.year, current.month + 1, 1);

    final rows = await db.query(
      'trades',
      columns: ['trade_status', 'trade_direction', 'volume_amount', 'fee_per_hundred',
        'entry_price', 'exit_price', 'final_pnl', 'exit_time'],
      where: 'trade_status = ? AND exit_time IS NOT NULL',
      whereArgs: ['closed'],
    );
    double todayPnl = 0, weekPnl = 0, monthPnl = 0;
    for (final row in rows) {
      final exitTime = DateTime.tryParse(row['exit_time']?.toString() ?? '');
      if (exitTime == null) continue;
      final pnl = ProfitTargetsCalculator.tradePnl(row);
      if (!exitTime.isBefore(todayStart) && exitTime.isBefore(tomorrow)) todayPnl += pnl;
      if (!exitTime.isBefore(weekStart) && exitTime.isBefore(nextWeek)) weekPnl += pnl;
      if (!exitTime.isBefore(monthStart) && exitTime.isBefore(nextMonth)) monthPnl += pnl;
    }

    final openRows = await db.query('trades', where: 'trade_status = ?', whereArgs: ['open']);
    final openSymbols = openRows
        .map((row) => row['asset_symbol']?.toString().trim().toUpperCase() ?? '')
        .where((symbol) => symbol.isNotEmpty)
        .toSet();
    var floatingPnl = 0.0;
    var openMargin = 0.0;
    if (openSymbols.isNotEmpty) {
      await LivePriceSettingsStore.instance.load();
      try {
        final prices = await LivePricesService.fetch(openSymbols);
        for (final row in openRows) {
          final symbol = row['asset_symbol']?.toString().trim().toUpperCase() ?? '';
          final price = prices[symbol];
          if (price == null || price <= 0) continue;
          final trade = Trade.fromMap(row);
          floatingPnl += PnlCalculator.netPnl(trade, price);
          openMargin += trade.marginAmount;
        }
      } catch (_) {
        // Keep the live floating summary at zero if LBank is unavailable.
      }
    }
    final floatingRoi = openMargin > 0 ? floatingPnl / openMargin * 100 : 0.0;

    final dailyAmount = ProfitTargetsCalculator.targetAmount(initialBalance: initialBalance, targetPercent: dailyPercent);
    final weeklyAmount = ProfitTargetsCalculator.targetAmount(initialBalance: initialBalance, targetPercent: weeklyPercent);
    final monthlyAmount = ProfitTargetsCalculator.targetAmount(initialBalance: initialBalance, targetPercent: monthlyPercent);
    return {
      'initial_balance': initialBalance,
      'open_floating_pnl': floatingPnl,
      'open_floating_roi_percent': floatingRoi,
      'daily_target_percent': dailyPercent, 'weekly_target_percent': weeklyPercent, 'monthly_target_percent': monthlyPercent,
      'daily_target_amount': dailyAmount, 'weekly_target_amount': weeklyAmount, 'monthly_target_amount': monthlyAmount,
      'today_pnl': todayPnl, 'week_pnl': weekPnl, 'month_pnl': monthPnl,
      'daily_progress': ProfitTargetsCalculator.progressPercent(realizedPnl: todayPnl, targetAmount: dailyAmount),
      'weekly_progress': ProfitTargetsCalculator.progressPercent(realizedPnl: weekPnl, targetAmount: weeklyAmount),
      'monthly_progress': ProfitTargetsCalculator.progressPercent(realizedPnl: monthPnl, targetAmount: monthlyAmount),
    };
  }

  Future<void> saveTargets({required double dailyPercent, required double weeklyPercent, required double monthlyPercent}) async {
    final db = await AppDatabase.instance.database;
    final values = <String, Object?>{
      'daily_target_percent': dailyPercent, 'weekly_target_percent': weeklyPercent, 'monthly_target_percent': monthlyPercent,
    };
    final rows = await db.query('account_info', columns: ['id'], limit: 1);
    if (rows.isEmpty) {
      await db.insert('account_info', {
        'initial_balance': 0.0, 'daily_target_amount': 0.0, 'weekly_target_amount': 0.0, 'monthly_target_amount': 0.0, ...values,
      });
    } else {
      await db.update('account_info', values, where: 'id = ?', whereArgs: [rows.first['id']]);
    }
  }
}
