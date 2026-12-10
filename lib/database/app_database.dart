import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final root = await getDatabasesPath();
    _db = await openDatabase(
      p.join(root, 'portfo_azar.db'),
      version: 2,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE account_info (id INTEGER PRIMARY KEY AUTOINCREMENT, initial_balance REAL NOT NULL DEFAULT 0, daily_target_amount REAL NOT NULL DEFAULT 0, weekly_target_amount REAL NOT NULL DEFAULT 0, monthly_target_amount REAL NOT NULL DEFAULT 0, daily_target_percent REAL NOT NULL DEFAULT 0, weekly_target_percent REAL NOT NULL DEFAULT 0, monthly_target_percent REAL NOT NULL DEFAULT 0)',
        );
        await db.execute(
          'CREATE TABLE assets (asset_id INTEGER PRIMARY KEY AUTOINCREMENT, asset_symbol TEXT NOT NULL UNIQUE, asset_name TEXT NOT NULL DEFAULT \'\', asset_enabled INTEGER NOT NULL DEFAULT 1, created_at TEXT NOT NULL)',
        );
        await db.execute(
          'CREATE TABLE trades (trade_id TEXT PRIMARY KEY, asset_symbol TEXT NOT NULL, trade_status TEXT NOT NULL, trade_direction TEXT NOT NULL, volume_amount REAL NOT NULL DEFAULT 0, fee_per_hundred REAL NOT NULL DEFAULT 0, entry_price REAL, exit_price REAL, final_pnl REAL NOT NULL DEFAULT 0, entry_time TEXT NOT NULL, exit_time TEXT)',
        );
        await db.insert('assets', {
          'asset_symbol': 'GOLDUSDT',
          'asset_name': 'Gold USDT',
          'asset_enabled': 1,
          'created_at': DateTime.now().toIso8601String(),
        });
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            'ALTER TABLE account_info ADD COLUMN daily_target_percent REAL NOT NULL DEFAULT 0',
          );
          await db.execute(
            'ALTER TABLE account_info ADD COLUMN weekly_target_percent REAL NOT NULL DEFAULT 0',
          );
          await db.execute(
            'ALTER TABLE account_info ADD COLUMN monthly_target_percent REAL NOT NULL DEFAULT 0',
          );
        }
      },
    );
    return _db!;
  }
}
