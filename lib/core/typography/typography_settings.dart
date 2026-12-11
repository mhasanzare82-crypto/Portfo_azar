import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import '../../database/app_database.dart';

/// Independent, persisted typography preferences. These values only affect rendering.
class TypographySettings extends ChangeNotifier {
  TypographySettings._();
  static final TypographySettings instance = TypographySettings._();
  static const fontFamilies = <String>[
    'Vazirmatn', 'Cairo', 'Noto Sans Arabic', 'Roboto', 'Lato', 'Open Sans',
  ];
  double _textSize = 15, _numberSize = 16, _symbolSize = 22;
  String _textFont = 'Vazirmatn', _numberFont = 'Roboto';
  bool _loaded = false;
  double get textSize => _textSize;
  double get numberSize => _numberSize;
  double get symbolSize => _symbolSize;
  String get textFont => _textFont;
  String get numberFont => _numberFont;
  bool get isLoaded => _loaded;

  Future<void> load() async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query('app_settings',
      where: 'setting_key IN (?, ?, ?, ?, ?)',
      whereArgs: const ['typography_text_size','typography_number_size','typography_symbol_size','typography_text_font','typography_number_font']);
    final values = <String,String>{for(final row in rows) row['setting_key'] as String: row['setting_value'] as String};
    _textSize = (double.tryParse(values['typography_text_size'] ?? '') ?? 15).clamp(12,24).toDouble();
    _numberSize = (double.tryParse(values['typography_number_size'] ?? '') ?? 16).clamp(12,30).toDouble();
    _symbolSize = (double.tryParse(values['typography_symbol_size'] ?? '') ?? 22).clamp(12,40).toDouble();
    _textFont = _validFont(values['typography_text_font'],'Vazirmatn');
    _numberFont = _validFont(values['typography_number_font'],'Roboto');
    _loaded = true;
    notifyListeners();
  }

  String _validFont(String? value,String fallback) => value != null && fontFamilies.contains(value) ? value : fallback;

  Future<void> update({double? textSize,double? numberSize,double? symbolSize,String? textFont,String? numberFont}) async {
    final t=(textSize ?? _textSize).clamp(12,24).toDouble();
    final n=(numberSize ?? _numberSize).clamp(12,30).toDouble();
    final s=(symbolSize ?? _symbolSize).clamp(12,40).toDouble();
    final tf=_validFont(textFont ?? _textFont,'Vazirmatn');
    final nf=_validFont(numberFont ?? _numberFont,'Roboto');
    final values=<String,String>{
      'typography_text_size':t.toString(),'typography_number_size':n.toString(),
      'typography_symbol_size':s.toString(),'typography_text_font':tf,'typography_number_font':nf,
    };
    final db=await AppDatabase.instance.database;
    await db.transaction((txn) async {
      for(final entry in values.entries) {
        await txn.insert('app_settings',{'setting_key':entry.key,'setting_value':entry.value},conflictAlgorithm:ConflictAlgorithm.replace);
      }
    });
    _textSize=t; _numberSize=n; _symbolSize=s; _textFont=tf; _numberFont=nf; _loaded=true;
    notifyListeners();
  }

  Future<void> reset() => update(textSize:15,numberSize:16,symbolSize:22,textFont:'Vazirmatn',numberFont:'Roboto');
}
