import 'dart:convert';
import 'package:http/http.dart' as http;

/// Public LBank USDT perpetual market quotes.
class LivePricesService {
  static const _endpoint =
      'https://lbkperp.lbank.com/cfd/openApi/v1/pub/marketData';

  static Future<Map<String, double>> fetch(Set<String> symbols) async {
    final wanted = <String, String>{};
    for (final symbol in symbols) {
      final normalized = _normalizeSymbol(symbol);
      if (normalized.isNotEmpty) wanted[normalized] = symbol.trim().toUpperCase();
    }
    if (wanted.isEmpty) return {};

    final uri = Uri.parse(_endpoint)
        .replace(queryParameters: const {'productGroup': 'SwapU'});
    final response = await http.get(
      uri,
      headers: const {'Accept': 'application/json'},
    ).timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('LBank HTTP ${response.statusCode}: ${response.body.substring(0, response.body.length < 240 ? response.body.length : 240)}');
    }

    final dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw const FormatException('پاسخ LBank قالب JSON معتبر ندارد.');
    }

    final rows = <String, Map<String, dynamic>>{};
    _collectRows(decoded, rows);
    final output = <String, double>{};
    for (final entry in wanted.entries) {
      final row = rows[entry.key];
      if (row == null) continue;
      final rawPrice = _readIgnoreCase(row, const [
        'lastPrice', 'last', 'price', 'close', 'markedPrice', 'markPrice',
      ]);
      final price = double.tryParse(rawPrice?.toString().replaceAll(',', '') ?? '');
      if (price != null && price.isFinite && price > 0) {
        output[entry.value] = price;
      }
    }

    if (output.isEmpty) {
      final samples = rows.keys.take(8).join(', ');
      throw FormatException(
        'LBank پاسخ داد، اما نمادهای درخواستی پیدا نشدند. '
        'نمادهای نمونه در پاسخ: ${samples.isEmpty ? 'هیچ‌کدام' : samples}',
      );
    }
    return output;
  }

  static void _collectRows(dynamic node, Map<String, Map<String, dynamic>> rows) {
    if (node is List) {
      for (final item in node) {
        _collectRows(item, rows);
      }
      return;
    }
    if (node is! Map) return;

    final map = <String, dynamic>{};
    node.forEach((key, value) => map[key.toString()] = value);

    // Some API responses use a map keyed by the trading symbol rather than
    // including a symbol field inside every ticker object.
    for (final entry in map.entries) {
      if (entry.value is Map) {
        final keyedSymbol = _normalizeSymbol(entry.key);
        if (keyedSymbol.isNotEmpty) {
          final keyedRow = <String, dynamic>{};
          (entry.value as Map).forEach(
            (key, value) => keyedRow[key.toString()] = value,
          );
          rows.putIfAbsent(keyedSymbol, () => keyedRow);
        }
      }
    }

    final rawSymbol = _readIgnoreCase(map, const [
      'symbol', 's', 'instrument', 'contract', 'contractCode',
      'instrumentId', 'instId', 'symbolName', 'pair',
    ]);
    if (rawSymbol != null) {
      final symbol = _normalizeSymbol(rawSymbol.toString());
      if (symbol.isNotEmpty) rows[symbol] = map;
    }

    // Handles wrappers such as {data: [...]}, {result: [...]}, and nested maps.
    for (final value in map.values) {
      if (value is Map || value is List) _collectRows(value, rows);
    }
  }

  static dynamic _readIgnoreCase(Map<String, dynamic> map, List<String> keys) {
    for (final wanted in keys) {
      for (final entry in map.entries) {
        if (entry.key.toLowerCase() == wanted.toLowerCase() &&
            entry.value != null) {
          return entry.value;
        }
      }
    }
    return null;
  }

  static String _normalizeSymbol(String value) {
    var normalized = value.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    if (normalized.endsWith('SWAP')) {
      normalized = normalized.substring(0, normalized.length - 4);
    }
    return normalized;
  }
}
