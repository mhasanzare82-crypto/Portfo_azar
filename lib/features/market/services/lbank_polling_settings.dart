import 'package:sqflite/sqflite.dart';

import '../../../database/app_database.dart';

class LBankPollingSettings {
  static const int defaultIntervalSeconds = 12;
  static const int minimumIntervalSeconds = 5;
  static const int maximumIntervalSeconds = 3600;
  static const String _key = 'lbank_price_interval_seconds';

  static Future<int> getIntervalSeconds() async {
    final db = await AppDatabase.instance.database;
    await db.execute('''
      CREATE TABLE IF NOT EXISTS app_preferences (
        preference_key TEXT PRIMARY KEY,
        preference_value TEXT NOT NULL
      )
    ''');
    final rows = await db.query(
      'app_preferences',
      columns: ['preference_value'],
      where: 'preference_key = ?',
      whereArgs: [_key],
      limit: 1,
    );
    if (rows.isEmpty) return defaultIntervalSeconds;
    final value = int.tryParse(rows.first['preference_value']?.toString() ?? '');
    if (value == null) return defaultIntervalSeconds;
    return value.clamp(minimumIntervalSeconds, maximumIntervalSeconds);
  }

  static Future<void> setIntervalSeconds(int seconds) async {
    if (seconds < minimumIntervalSeconds || seconds > maximumIntervalSeconds) {
      throw RangeError.range(
        seconds,
        minimumIntervalSeconds,
        maximumIntervalSeconds,
        'seconds',
      );
    }
    final db = await AppDatabase.instance.database;
    await db.execute('''
      CREATE TABLE IF NOT EXISTS app_preferences (
        preference_key TEXT PRIMARY KEY,
        preference_value TEXT NOT NULL
      )
    ''');
    await db.insert(
      'app_preferences',
      {'preference_key': _key, 'preference_value': seconds.toString()},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
