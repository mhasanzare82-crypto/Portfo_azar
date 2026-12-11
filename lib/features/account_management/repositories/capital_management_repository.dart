import '../../../database/app_database.dart';
import '../../../features/trade_management/services/live_prices_service.dart';
import '../calculators/capital_pnl_calculator.dart';

class CapitalManagementRepository {
  // Retain the last valid quote during a temporary exchange outage, but expose
  // whether each quote was refreshed in this request so the UI can label it.
  static final Map<String, double> _lastValidPrices = {};
  static final Map<String, DateTime> _lastUpdatedAt = {};

  Future<Map<String, Object?>> getCapitalSummary() async {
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

    final refreshedSymbols = <String>{};
    String? priceError;
    if (symbols.isEmpty) {
      // No open positions means no market quote is required.
      _lastValidPrices.clear();
      _lastUpdatedAt.clear();
    } else {
      try {
        final freshPrices = await LivePricesService.fetch(symbols);
        final updatedAt = DateTime.now();
        for (final entry in freshPrices.entries) {
          if (symbols.contains(entry.key) &&
              entry.value.isFinite &&
              entry.value > 0) {
            _lastValidPrices[entry.key] = entry.value;
            _lastUpdatedAt[entry.key] = updatedAt;
            refreshedSymbols.add(entry.key);
          }
        }
        final notReturned = symbols.difference(refreshedSymbols);
        if (notReturned.isNotEmpty) {
          priceError = 'برای برخی نمادها قیمت تازه از صرافی دریافت نشد.';
        }
      } catch (error) {
        priceError = error.toString();
      }
    }

    final realizedPnl = CapitalPnlCalculator.closedPnl(closedRows);
    final floatingPnl =
        CapitalPnlCalculator.floatingPnl(openRows, _lastValidPrices);
    final missingSymbols = symbols
        .where((symbol) => !_lastValidPrices.containsKey(symbol))
        .toList()
      ..sort();
    final staleSymbols = symbols
        .difference(refreshedSymbols)
        .where((symbol) => _lastValidPrices.containsKey(symbol))
        .toList()
      ..sort();

    DateTime? latestQuoteTime;
    for (final symbol in symbols) {
      final time = _lastUpdatedAt[symbol];
      if (time != null &&
          (latestQuoteTime == null || time.isAfter(latestQuoteTime))) {
        latestQuoteTime = time;
      }
    }

    return {
      'initial_capital': initialCapital,
      'realized_pnl': realizedPnl,
      'floating_pnl': floatingPnl,
      'current_capital': CapitalPnlCalculator.currentCapital(
        initialCapital: initialCapital,
        realizedPnl: realizedPnl,
        floatingPnl: floatingPnl,
      ),
      'open_trade_count': openRows.length,
      'closed_trade_count': closedRows.length,
      'price_fresh': symbols.difference(refreshedSymbols).isEmpty,
      'refreshed_symbols': refreshedSymbols.toList()..sort(),
      'stale_symbols': staleSymbols,
      'missing_symbols': missingSymbols,
      'price_error': priceError,
      'prices_updated_at': latestQuoteTime?.toIso8601String(),
    };
  }

  double _number(Object? value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}
