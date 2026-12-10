import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../database/app_database.dart';
import '../calculators/capital_pnl_calculator.dart';

class CapitalManagementRepository {
  static const _marketUrl = 'https://lbkperp.lbank.com/cfd/openApi/v1/pub/marketData';
  static Map<String, double> _lastValidPrices = {};

  Future<Map<String, Object?>> getCapitalSummary() async {
    final db = await AppDatabase.instance.database;
    final accountRows = await db.query('account_info', limit: 1);
    final initialCapital = accountRows.isEmpty ? 0.0 : _number(accountRows.first['initial_balance']);
    final closedRows = await db.query('trades', columns: ['trade_direction','volume_amount','fee_per_hundred','entry_price','exit_price','final_pnl'], where: 'trade_status = ?', whereArgs: ['closed']);
    final openRows = await db.query('trades', columns: ['asset_symbol','trade_direction','volume_amount','fee_per_hundred','entry_price'], where: 'trade_status = ?', whereArgs: ['open']);
    final symbols = openRows.map((r) => r['asset_symbol']?.toString().trim().toUpperCase() ?? '').where((s) => s.isNotEmpty).toSet();
    var priceFresh = false;
    if (symbols.isEmpty) {
      _lastValidPrices = {};
      priceFresh = true;
    } else {
      try {
        final response = await http.get(Uri.parse(_marketUrl).replace(queryParameters: {'productGroup':'SwapU'}), headers: {'Accept':'application/json'}).timeout(const Duration(seconds: 12));
        if (response.statusCode != 200) throw Exception('LBank HTTP ${response.statusCode}');
        final decoded = jsonDecode(response.body);
        final prices = <String,double>{};
        for (final symbol in symbols) {
          final item = _findSymbol(decoded, symbol);
          if (item == null) continue;
          final raw = item['lastPrice'] ?? item['last'] ?? item['price'] ?? item['close'];
          final price = double.tryParse(raw?.toString() ?? '');
          if (price != null && price.isFinite && price > 0) prices[symbol] = price;
        }
        _lastValidPrices = {..._lastValidPrices, ...prices};
        priceFresh = prices.length == symbols.length;
      } catch (_) {
        priceFresh = false;
      }
    }
    final realized = CapitalPnlCalculator.closedPnl(closedRows);
    final floating = CapitalPnlCalculator.floatingPnl(openRows, _lastValidPrices);
    final missing = symbols.where((s) => !_lastValidPrices.containsKey(s)).toList();
    return {
      'initial_capital': initialCapital,
      'realized_pnl': realized,
      'floating_pnl': floating,
      'current_capital': CapitalPnlCalculator.currentCapital(initialCapital: initialCapital, realizedPnl: realized, floatingPnl: floating),
      'open_trade_count': openRows.length,
      'closed_trade_count': closedRows.length,
      'price_fresh': priceFresh,
      'missing_symbols': missing,
      'prices_updated_at': priceFresh ? DateTime.now().toIso8601String() : null,
    };
  }

  Map<String,dynamic>? _findSymbol(dynamic data, String symbol) {
    if (data is List) {
      for (final row in data) {
        if (row is Map && _matches(row, symbol)) return Map<String,dynamic>.from(row);
      }
    } else if (data is Map) {
      final map = Map<String,dynamic>.from(data);
      if (_matches(map, symbol)) return map;
      for (final value in map.values) {
        final found = _findSymbol(value, symbol);
        if (found != null) return found;
      }
    }
    return null;
  }

  bool _matches(Map row, String symbol) {
    final value = (row['symbol'] ?? row['contractCode'] ?? row['instrumentId'] ?? row['s']).toString().toUpperCase();
    return value == symbol || value.replaceAll('_','').replaceAll('-','') == symbol.replaceAll('_','').replaceAll('-','');
  }

  double _number(Object? value) => value is num ? value.toDouble() : double.tryParse(value?.toString() ?? '') ?? 0;
}
