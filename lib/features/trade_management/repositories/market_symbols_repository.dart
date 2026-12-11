import 'package:sqflite/sqflite.dart';
import '../../../database/app_database.dart';
import '../models/market_symbol.dart';
import '../services/lbank_futures_service.dart';

/// Durable local cache for the LBank linear-futures symbol catalogue and quotes.
class MarketSymbolsRepository {
  static const _table = 'lbank_futures_symbols';

  Future<Database> _database() async {
    final db = await AppDatabase.instance.database;
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $_table (
        symbol TEXT PRIMARY KEY,
        last_price REAL NOT NULL,
        price_timestamp INTEGER NOT NULL,
        change_24h_percent REAL NOT NULL DEFAULT 0,
        is_active INTEGER NOT NULL DEFAULT 1,
        updated_at TEXT NOT NULL
      )
    ''');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_lbank_futures_active_symbol ON $_table(is_active, symbol)');
    return db;
  }

  /// Replaces the active catalogue only after a complete, valid API response.
  Future<void> saveSnapshot(List<MarketSymbol> symbols) async {
    if (symbols.isEmpty) throw ArgumentError('Empty LBank market snapshot');
    final db = await _database();
    await db.transaction((txn) async {
      await txn.update(_table, {'is_active': 0});
      final now = DateTime.now().toIso8601String();
      final batch = txn.batch();
      for (final item in symbols) {
        batch.insert(_table, {
          ...item.toMap(),
          'updated_at': now,
          'is_active': 1,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
      await batch.commit(noResult: true);
    });
  }

  Future<List<MarketSymbol>> searchSymbols(String query, {int limit = 40}) async {
    final db = await _database();
    final q = query.trim().toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    if (q.isEmpty) return const [];
    final rows = await db.query(
      _table,
      where: 'is_active = 1 AND symbol LIKE ?',
      whereArgs: ['%$q%'],
      orderBy: 'CASE WHEN symbol = ? THEN 0 ELSE 1 END, symbol ASC',
      whereArgs: null,
      limit: limit,
    );
    return rows.map((row) => MarketSymbol.fromMap(row)).toList(growable: false);
  }

  Future<MarketSymbol?> findSymbol(String rawSymbol) async {
    final symbol = LBankFuturesService.normalizeSymbol(rawSymbol);
    if (symbol.isEmpty) return null;
    final db = await _database();
    final rows = await db.query(_table, where: 'symbol = ? AND is_active = 1', whereArgs: [symbol], limit: 1);
    return rows.isEmpty ? null : MarketSymbol.fromMap(rows.first);
  }

  Future<Map<String, double>> getPrices(Iterable<String> rawSymbols) async {
    final symbols = rawSymbols.map(LBankFuturesService.normalizeSymbol).where((s) => s.isNotEmpty).toSet().toList();
    if (symbols.isEmpty) return {};
    final db = await _database();
    final placeholders = List.filled(symbols.length, '?').join(',');
    final rows = await db.rawQuery(
      'SELECT symbol, last_price FROM $_table WHERE is_active = 1 AND symbol IN ($placeholders)',
      symbols,
    );
    return {for (final row in rows) row['symbol'].toString(): (row['last_price'] as num).toDouble()};
  }
}
