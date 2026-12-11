import '../../../database/app_database.dart';
import '../calculators/capital_pnl_calculator.dart';

class CapitalManagementRepository {
  Future<Map<String, Object?>> getCapitalSummary({Map<String, double> prices = const {}}) async {
    final db = await AppDatabase.instance.database;
    final accountRows = await db.query('account_info', limit: 1);
    final initialCapital = accountRows.isEmpty
        ? 0.0
        : _number(accountRows.first['initial_balance']);

    final closedRows = await db.query(
      'trades',
      columns: [
        'trade_direction',
        'volume_amount',
        'fee_per_hundred',
        'entry_price',
        'exit_price',
        'final_pnl',
      ],
      where: 'trade_status = ?',
      whereArgs: ['closed'],
    );
    final openRows = await db.query(
      'trades',
      columns: [
        'asset_symbol',
        'trade_direction',
        'volume_amount',
        'fee_per_hundred',
        'entry_price',
      ],
      where: 'trade_status = ?',
      whereArgs: ['open'],
    );

    final symbols = openRows
        .map((row) => row['asset_symbol']?.toString().trim().toUpperCase() ?? '')
        .where((symbol) => symbol.isNotEmpty)
        .toSet();
    final missingSymbols = symbols
        .where((symbol) => !(prices[symbol] != null && prices[symbol]! > 0))
        .toList()
      ..sort();

    final realizedPnl = CapitalPnlCalculator.closedPnl(closedRows);
    final floatingPnl = missingSymbols.isEmpty
        ? CapitalPnlCalculator.floatingPnl(openRows, prices)
        : null;
    return {
      'initial_capital': initialCapital,
      'realized_pnl': realizedPnl,
      'floating_pnl': floatingPnl,
      'current_capital': floatingPnl == null
          ? null
          : CapitalPnlCalculator.currentCapital(
              initialCapital: initialCapital,
              realizedPnl: realizedPnl,
              floatingPnl: floatingPnl,
            ),
      'open_trade_count': openRows.length,
      'closed_trade_count': closedRows.length,
      'price_fresh': missingSymbols.isEmpty,
      'refreshed_symbols': symbols.where((symbol) => prices[symbol] != null && prices[symbol]! > 0).toList(),
      'stale_symbols': <String>[],
      'missing_symbols': missingSymbols,
      'price_error': missingSymbols.isEmpty ? null : 'قیمت معتبر برای همه نمادهای معاملات باز دریافت نشده است.',
      'prices_updated_at': null,
    };
  }

  double _number(Object? value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}
