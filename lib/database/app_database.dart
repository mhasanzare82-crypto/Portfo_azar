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
      version: 3,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE account_info (id INTEGER PRIMARY KEY AUTOINCREMENT, initial_balance REAL NOT NULL DEFAULT 0, daily_target_amount REAL NOT NULL DEFAULT 0, weekly_target_amount REAL NOT NULL DEFAULT 0, monthly_target_amount REAL NOT NULL DEFAULT 0, daily_target_percent REAL NOT NULL DEFAULT 0, weekly_target_percent REAL NOT NULL DEFAULT 0, monthly_target_percent REAL NOT NULL DEFAULT 0)',
        );
        await db.execute(
          'CREATE TABLE assets (asset_id INTEGER PRIMARY KEY AUTOINCREMENT, asset_symbol TEXT NOT NULL UNIQUE, asset_name TEXT NOT NULL DEFAULT \'\', asset_enabled INTEGER NOT NULL DEFAULT 1, created_at TEXT NOT NULL)',
        );
        await _createTradesSchema(db);
        await db.insert('assets', {
          'asset_symbol': 'GOLDUSDT',
          'asset_name': 'Gold USDT',
          'asset_enabled': 1,
          'created_at': DateTime.now().toIso8601String(),
        });
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE account_info ADD COLUMN daily_target_percent REAL NOT NULL DEFAULT 0');
          await db.execute('ALTER TABLE account_info ADD COLUMN weekly_target_percent REAL NOT NULL DEFAULT 0');
          await db.execute('ALTER TABLE account_info ADD COLUMN monthly_target_percent REAL NOT NULL DEFAULT 0');
        }
        if (oldVersion < 3) {
          await _upgradeTradesSchema(db);
        }
      },
    );
    return _db!;
  }

  Future<void> _createTradesSchema(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE trades (
        trade_id TEXT PRIMARY KEY,
        asset_symbol TEXT NOT NULL,
        trade_direction TEXT NOT NULL,
        trade_type TEXT NOT NULL DEFAULT 'scalp',
        trade_status TEXT NOT NULL,
        trade_timeframe TEXT NOT NULL DEFAULT '',
        margin_mode TEXT NOT NULL DEFAULT 'isolated',
        liquidation_price REAL NOT NULL DEFAULT 0,
        maintenance_margin_ratio REAL NOT NULL DEFAULT 0,
        budget_cost REAL NOT NULL DEFAULT 0,
        dollar_rate REAL NOT NULL DEFAULT 0,
        margin_amount REAL NOT NULL DEFAULT 0,
        leverage_value REAL NOT NULL DEFAULT 0,
        volume_amount REAL NOT NULL DEFAULT 0,
        fee_per_hundred REAL NOT NULL DEFAULT 0,
        trade_fee REAL NOT NULL DEFAULT 0,
        entry_price REAL,
        exit_price REAL,
        stop_price REAL,
        target_price REAL,
        risk_distance REAL NOT NULL DEFAULT 0,
        reward_distance REAL NOT NULL DEFAULT 0,
        risk_value REAL NOT NULL DEFAULT 0,
        reward_value REAL NOT NULL DEFAULT 0,
        trade_risk_reward REAL NOT NULL DEFAULT 0,
        final_pnl REAL NOT NULL DEFAULT 0,
        final_roi_percent REAL NOT NULL DEFAULT 0,
        final_roi_dollar REAL NOT NULL DEFAULT 0,
        final_risk_reward REAL NOT NULL DEFAULT 0,
        max_drawdown_price_percent REAL NOT NULL DEFAULT 0,
        max_drawdown_dollar REAL NOT NULL DEFAULT 0,
        max_drawdown_margin_percent REAL NOT NULL DEFAULT 0,
        duration_seconds INTEGER NOT NULL DEFAULT 0,
        entry_setup TEXT NOT NULL DEFAULT '',
        entry_reason TEXT NOT NULL DEFAULT '',
        entry_motivation TEXT NOT NULL DEFAULT '',
        expected_scenario TEXT NOT NULL DEFAULT '',
        entry_time TEXT NOT NULL,
        exit_time TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE trade_images (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        trade_id TEXT NOT NULL,
        image_path TEXT NOT NULL,
        FOREIGN KEY(trade_id) REFERENCES trades(trade_id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE trade_pnl_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        trade_id TEXT NOT NULL,
        recorded_at TEXT NOT NULL,
        market_price REAL NOT NULL DEFAULT 0,
        pnl_usdt REAL NOT NULL DEFAULT 0,
        roi_percent REAL NOT NULL DEFAULT 0,
        FOREIGN KEY(trade_id) REFERENCES trades(trade_id) ON DELETE CASCADE
      )
    ''');
    await db.execute('CREATE INDEX idx_trades_status_time ON trades(trade_status, entry_time)');
    await db.execute('CREATE INDEX idx_trade_pnl_history_trade_time ON trade_pnl_history(trade_id, recorded_at)');
  }

  Future<void> _upgradeTradesSchema(DatabaseExecutor db) async {
    const columns = <String, String>{
      'trade_type': "TEXT NOT NULL DEFAULT 'scalp'",
      'trade_timeframe': "TEXT NOT NULL DEFAULT ''",
      'margin_mode': "TEXT NOT NULL DEFAULT 'isolated'",
      'liquidation_price': 'REAL NOT NULL DEFAULT 0',
      'maintenance_margin_ratio': 'REAL NOT NULL DEFAULT 0',
      'budget_cost': 'REAL NOT NULL DEFAULT 0',
      'dollar_rate': 'REAL NOT NULL DEFAULT 0',
      'margin_amount': 'REAL NOT NULL DEFAULT 0',
      'leverage_value': 'REAL NOT NULL DEFAULT 0',
      'trade_fee': 'REAL NOT NULL DEFAULT 0',
      'stop_price': 'REAL',
      'target_price': 'REAL',
      'risk_distance': 'REAL NOT NULL DEFAULT 0',
      'reward_distance': 'REAL NOT NULL DEFAULT 0',
      'risk_value': 'REAL NOT NULL DEFAULT 0',
      'reward_value': 'REAL NOT NULL DEFAULT 0',
      'trade_risk_reward': 'REAL NOT NULL DEFAULT 0',
      'final_roi_percent': 'REAL NOT NULL DEFAULT 0',
      'final_roi_dollar': 'REAL NOT NULL DEFAULT 0',
      'final_risk_reward': 'REAL NOT NULL DEFAULT 0',
      'max_drawdown_price_percent': 'REAL NOT NULL DEFAULT 0',
      'max_drawdown_dollar': 'REAL NOT NULL DEFAULT 0',
      'max_drawdown_margin_percent': 'REAL NOT NULL DEFAULT 0',
      'duration_seconds': 'INTEGER NOT NULL DEFAULT 0',
      'entry_setup': "TEXT NOT NULL DEFAULT ''",
      'entry_reason': "TEXT NOT NULL DEFAULT ''",
      'entry_motivation': "TEXT NOT NULL DEFAULT ''",
      'expected_scenario': "TEXT NOT NULL DEFAULT ''",
    };
    final existing = await db.rawQuery('PRAGMA table_info(trades)');
    final existingNames = existing.map((row) => row['name'] as String).toSet();
    for (final entry in columns.entries) {
      if (!existingNames.contains(entry.key)) {
        await db.execute('ALTER TABLE trades ADD COLUMN ${entry.key} ${entry.value}');
      }
    }
    await db.execute('''
      CREATE TABLE IF NOT EXISTS trade_images (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        trade_id TEXT NOT NULL,
        image_path TEXT NOT NULL,
        FOREIGN KEY(trade_id) REFERENCES trades(trade_id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS trade_pnl_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        trade_id TEXT NOT NULL,
        recorded_at TEXT NOT NULL,
        market_price REAL NOT NULL DEFAULT 0,
        pnl_usdt REAL NOT NULL DEFAULT 0,
        roi_percent REAL NOT NULL DEFAULT 0,
        FOREIGN KEY(trade_id) REFERENCES trades(trade_id) ON DELETE CASCADE
      )
    ''');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_trades_status_time ON trades(trade_status, entry_time)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_trade_pnl_history_trade_time ON trade_pnl_history(trade_id, recorded_at)');
  }
}
