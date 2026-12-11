import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import '../database/app_database.dart';

/// Persists the polling interval used for LBank public perpetual prices.
class LivePriceSettingsStore {
  LivePriceSettingsStore._();
  static final LivePriceSettingsStore instance = LivePriceSettingsStore._();

  static const int defaultIntervalSeconds = 12;
  static const int minimumIntervalSeconds = 3;
  static const int maximumIntervalSeconds = 3600;
  static const String _preferenceKey = 'lbank_price_update_interval_seconds';

  final ValueNotifier<int> intervalSeconds =
      ValueNotifier<int>(defaultIntervalSeconds);
  bool _loaded = false;
  Future<void>? _loading;

  Future<void> load() async {
    if (_loaded) return;
    if (_loading != null) return _loading!;
    _loading = _loadFromDatabase();
    try {
      await _loading;
    } finally {
      _loading = null;
    }
  }

  Future<void> _loadFromDatabase() async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query(
      'app_preferences',
      columns: ['preference_value'],
      where: 'preference_key = ?',
      whereArgs: [_preferenceKey],
      limit: 1,
    );
    if (rows.isNotEmpty) {
      final saved = int.tryParse(rows.first['preference_value'] as String);
      if (saved != null &&
          saved >= minimumIntervalSeconds &&
          saved <= maximumIntervalSeconds) {
        intervalSeconds.value = saved;
      }
    }
    _loaded = true;
  }

  Future<void> setIntervalSeconds(int seconds) async {
    if (seconds < minimumIntervalSeconds ||
        seconds > maximumIntervalSeconds) {
      throw RangeError.range(
        seconds,
        minimumIntervalSeconds,
        maximumIntervalSeconds,
        'seconds',
      );
    }
    await load();
    final db = await AppDatabase.instance.database;
    await db.insert(
      'app_preferences',
      {
        'preference_key': _preferenceKey,
        'preference_value': seconds.toString(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    intervalSeconds.value = seconds;
  }
}
