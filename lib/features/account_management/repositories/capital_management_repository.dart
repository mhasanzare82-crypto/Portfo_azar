import '../../../database/app_database.dart';
import '../../../core/live_price_settings_store.dart';
import '../../trade_management/services/live_prices_service.dart';
import '../../trade_management/calculators/pnl_calculator.dart';
import '../../trade_management/models/trade.dart';
import '../calculators/capital_pnl_calculator.dart';

class CapitalManagementRepository {
  static Map<String, double> _lastValidPrices = {};
  static DateTime? _lastPricesUpdatedAt;

  Future<Map<String, Object?>> getCapitalSummary() async {
    final db = await AppDatabase.instance.database;
    final accountRows = await db.query('account_info', limit: 1);
    final initialCapital = accountRows.isEmpty ? 0.0 : _number(accountRows.first['initial_balance']);
    final closedRows = await db.query('trades', columns: ['trade_direction','volume_amount','fee_per_hundred','entry_price','exit_price','final_pnl'], where: 'trade_status = ?', whereArgs: ['closed']);
    final openRows = await db.query('trades', where: 'trade_status = ?', whereArgs: ['open']);
    final symbols = openRows.map((r) => r['asset_symbol']?.toString().trim().toUpperCase() ?? '').where((s) => s.isNotEmpty).toSet();
    var priceFresh = symbols.isEmpty;
    await LivePriceSettingsStore.instance.load();
    if (symbols.isEmpty) {
      _lastValidPrices = {};
      _lastPricesUpdatedAt = DateTime.now();
    } else {
      try {
        final prices = await LivePricesService.fetch(symbols);
        _lastValidPrices = {..._lastValidPrices, ...prices};
        priceFresh = symbols.every(_lastValidPrices.containsKey);
        if (prices.isNotEmpty) _lastPricesUpdatedAt = DateTime.now();
      } catch (_) {
        priceFresh = false;
      }
    }
    final realized = CapitalPnlCalculator.closedPnl(closedRows);
    final floating = _calculateFloating(openRows);
    final margin = openRows.fold<double>(0, (sum, row) => sum + _number(row['margin_amount']));
    final floatingRoi = margin > 0 ? floating / margin * 100 : 0.0;
    final missing = symbols.where((s) => !_lastValidPrices.containsKey(s)).toList();
    return {
      'initial_capital': initialCapital,
      'realized_pnl': realized,
      'floating_pnl': floating,
      'floating_roi_percent': floatingRoi,
      'current_capital': CapitalPnlCalculator.currentCapital(initialCapital: initialCapital, realizedPnl: realized, floatingPnl: floating),
      'open_trade_count': openRows.length,
      'closed_trade_count': closedRows.length,
      'price_fresh': priceFresh,
      'missing_symbols': missing,
      'prices_updated_at': _lastPricesUpdatedAt?.toIso8601String(),
      'price_update_interval_seconds': LivePriceSettingsStore.instance.intervalSeconds.value,
    };
  }

  double _calculateFloating(List<Map<String, Object?>> rows) {
    var total = 0.0;
    for (final row in rows) {
      final symbol = row['asset_symbol']?.toString().trim().toUpperCase() ?? '';
      final price = _lastValidPrices[symbol];
      if (price == null) continue;
      try {
        final trade = Trade.fromMap(row);
        total += PnlCalculator.netPnl(trade, price);
      } catch (_) {
        // Skip malformed rows rather than corrupting the account summary.
      }
    }
    return total;
  }

  double _number(Object? value) => value is num ? value.toDouble() : double.tryParse(value?.toString() ?? '') ?? 0;
}
