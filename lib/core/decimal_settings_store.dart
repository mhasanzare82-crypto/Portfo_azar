import 'package:sqflite/sqflite.dart';
import '../database/app_database.dart';

/// Global display precision settings.
///
/// A field has one canonical key across the entire application. The [page]
/// argument is retained in the public API for backward compatibility only;
/// it never scopes a setting to a page.
class DecimalSettingsStore {
  DecimalSettingsStore._();
  static final DecimalSettingsStore instance = DecimalSettingsStore._();

  static const String _globalPage = '__global__';
  final Map<String, int> _values = {};
  bool _loaded = false;
  bool _persianDigits = false;
  bool _thousandsSeparator = false;
  Future<void>? _loading;

  static const Map<String, String> _aliases = {
    'trade_entry': 'entry_price',
    'entry_price': 'entry_price',
    'current_exit_price': 'exit_price',
    'exit_price': 'exit_price',
    'trade_margin': 'margin',
    'open_margin': 'margin',
    'margin': 'margin',
    'trade_leverage': 'leverage',
    'leverage': 'leverage',
    'volume': 'volume',
    'stop_loss': 'stop_loss',
    'take_profit': 'take_profit',
    'fee': 'fee',
    'trade_pnl': 'pnl',
    'realized_pnl': 'pnl',
    'floating_pnl': 'pnl',
    'today_pnl': 'pnl',
    'week_pnl': 'pnl',
    'month_pnl': 'pnl',
    'pnl': 'pnl',
    'history_pnl': 'pnl',
    'risk_reward': 'risk_reward',
    'history_market_price': 'market_price',
    'market_price': 'market_price',
    'history_roi': 'roi',
    'roi': 'roi',
    'initial_balance': 'initial_capital',
    'initial_capital': 'initial_capital',
    'current_capital': 'current_capital',
    'daily_target_percent': 'daily_target_percent',
    'weekly_target_percent': 'weekly_target_percent',
    'monthly_target_percent': 'monthly_target_percent',
    'today_target_amount': 'target_amount',
    'week_target_amount': 'target_amount',
    'month_target_amount': 'target_amount',
    'daily_target_amount': 'target_amount',
    'weekly_target_amount': 'target_amount',
    'monthly_target_amount': 'target_amount',
    'target_amount': 'target_amount',
    'today_progress': 'target_progress',
    'week_progress': 'target_progress',
    'month_progress': 'target_progress',
    'daily_progress': 'target_progress',
    'weekly_progress': 'target_progress',
    'monthly_progress': 'target_progress',
    'target_progress': 'target_progress',
  };

  String _canonical(String field) => _aliases[field] ?? field;

  /// Loads all saved values, including legacy page-scoped rows.
  /// Existing values are migrated in memory to their global field identity.
  Future<void> loadPage(String page) async {
    if (_loaded) return;
    if (_loading != null) return _loading!;
    _loading = _loadAll();
    try {
      await _loading;
    } finally {
      _loading = null;
    }
  }

  Future<void> _loadAll() async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query(
      'decimal_display_settings',
      columns: ['page_key', 'field_key', 'decimal_places'],
      orderBy: "CASE WHEN page_key = '$_globalPage' THEN 0 ELSE 1 END",
    );
    for (final row in rows) {
      final field = _canonical(row['field_key'] as String);
      final value = (row['decimal_places'] as int).clamp(0, 5).toInt();
      // A previously saved global value always wins over legacy page values.
      if (row['page_key'] == _globalPage || !_values.containsKey(field)) {
        _values[field] = value;
      }
    }
    final preferences = await db.query('app_preferences');
    for (final preference in preferences) {
      final key = preference['preference_key'] as String;
      final value = preference['preference_value'] == 'true';
      if (key == 'persian_digits') _persianDigits = value;
      if (key == 'thousands_separator') _thousandsSeparator = value;
    }
    _loaded = true;
  }

  int decimals(String page, String field, {int fallback = 2}) =>
      _values[_canonical(field)] ?? fallback.clamp(0, 5).toInt();

  String format(String page, String field, num? value, {int fallback = 2}) {
    if (value == null) return '—';
    var result = value.toStringAsFixed(decimals(page, field, fallback: fallback));
    if (_thousandsSeparator) {
      final parts = result.split('.');
      final integer = parts.first;
      final sign = integer.startsWith('-') ? '-' : '';
      final digits = sign.isNotEmpty ? integer.substring(1) : integer;
      final grouped = digits.replaceAllMapped(RegExp(r'\\B(?=(\\d{3})+(?!\\d))'), (match) => ',');
      result = sign + grouped + (parts.length > 1 ? '.${parts[1]}' : '');
    }
    if (_persianDigits) {
      const latin = '0123456789';
      const persian = '۰۱۲۳۴۵۶۷۸۹';
      result = result.split('').map((character) {
        final index = latin.indexOf(character);
        return index < 0 ? character : persian[index];
      }).join();
    }
    return result;
  }

  bool get persianDigits => _persianDigits;
  bool get thousandsSeparator => _thousandsSeparator;

  Future<void> setPersianDigits(bool enabled) async {
    await loadPage(_globalPage);
    final db = await AppDatabase.instance.database;
    await db.insert('app_preferences', {'preference_key': 'persian_digits', 'preference_value': enabled.toString()}, conflictAlgorithm: ConflictAlgorithm.replace);
    _persianDigits = enabled;
  }

  Future<void> setThousandsSeparator(bool enabled) async {
    await loadPage(_globalPage);
    final db = await AppDatabase.instance.database;
    await db.insert('app_preferences', {'preference_key': 'thousands_separator', 'preference_value': enabled.toString()}, conflictAlgorithm: ConflictAlgorithm.replace);
    _thousandsSeparator = enabled;
  }

  /// Saves precision globally; [page] is ignored for compatibility.
  Future<void> setDecimals(String page, String field, int places) async {
    await loadPage(page);
    final safe = places.clamp(0, 5).toInt();
    final canonicalField = _canonical(field);
    final db = await AppDatabase.instance.database;
    await db.insert(
      'decimal_display_settings',
      {
        'page_key': _globalPage,
        'field_key': canonicalField,
        'decimal_places': safe,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    _values[canonicalField] = safe;
  }
}
