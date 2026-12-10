import 'package:sqflite/sqflite.dart';
import '../database/app_database.dart';

class DecimalSettingsStore {
  DecimalSettingsStore._();
  static final DecimalSettingsStore instance = DecimalSettingsStore._();
  final Map<String, int> _values = {};

  String _key(String page, String field) => '$page::$field';

  Future<void> loadPage(String page) async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query(
      'decimal_display_settings',
      columns: ['field_key', 'decimal_places'],
      where: 'page_key = ?',
      whereArgs: [page],
    );
    for (final row in rows) {
      _values[_key(page, row['field_key'] as String)] =
          (row['decimal_places'] as int).clamp(0, 5).toInt();
    }
  }

  int decimals(String page, String field, {int fallback = 2}) =>
      _values[_key(page, field)] ?? fallback.clamp(0, 5).toInt();

  String format(String page, String field, num? value, {int fallback = 2}) {
    if (value == null) return '—';
    return value.toStringAsFixed(decimals(page, field, fallback: fallback));
  }

  Future<void> setDecimals(String page, String field, int places) async {
    final safe = places.clamp(0, 5).toInt();
    final db = await AppDatabase.instance.database;
    await db.insert(
      'decimal_display_settings',
      {'page_key': page, 'field_key': field, 'decimal_places': safe},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    _values[_key(page, field)] = safe;
  }
}
