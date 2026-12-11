import 'dart:convert';
import 'package:http/http.dart' as http;

/// Reads public USDT linear-perpetual tickers from LBank V3.
/// No API key is required for public market data.
class LivePricesService {
  static const _endpoint =
      'https://openapi.lbank.com/api/v3/market/tickers';
  static const _maxSymbolsPerRequest = 100;

  /// Returns latest traded prices keyed by the normalized symbol used by the app.
  /// Supports inputs such as BTCUSDT, BTC/USDT, BTC_USDT, and BTC.
  static Future<Map<String, double>> fetch(Set<String> symbols) async {
    final requested = <String, String>{};
    for (final raw in symbols) {
      final original = raw.trim().toUpperCase();
      if (original.isEmpty) continue;
      final normalized = _normalizeSymbol(original);
      if (normalized.isNotEmpty) {
        requested.putIfAbsent(normalized, () => original);
      }
    }
    if (requested.isEmpty) return <String, double>{};

    final entries = requested.entries.toList(growable: false);
    final output = <String, double>{};

    for (var start = 0; start < entries.length; start += _maxSymbolsPerRequest) {
      final end = (start + _maxSymbolsPerRequest < entries.length)
          ? start + _maxSymbolsPerRequest
          : entries.length;
      final batch = entries.sublist(start, end);
      final timestampNs = DateTime.now().microsecondsSinceEpoch * 1000;
      final response = await http
          .post(
            Uri.parse(_endpoint),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              'ex-timestamp': timestampNs.toString(),
            },
            body: jsonEncode({
              'category': 'linear',
              'symbols': batch.map((entry) => entry.key).toList(),
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw Exception('LBank V3 HTTP ${response.statusCode}: ${response.body}');
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map) {
        throw const FormatException('Invalid LBank ticker response');
      }
      final code = int.tryParse(decoded['code']?.toString() ?? '');
      if (code != null && code != 200) {
        throw Exception(
          'LBank V3 error ${decoded['code']}: ${decoded['message'] ?? 'بدون پیام'}',
        );
      }

      final data = decoded['data'];
      final rows = data is Map ? data['list'] : data;
      if (rows is! List) {
        throw const FormatException('LBank ticker list is missing');
      }

      for (final item in rows) {
        if (item is! Map) continue;
        final row = Map<String, dynamic>.from(item);
        final symbol = _normalizeSymbol(
          (row['symbol'] ?? row['s'] ?? '').toString(),
        );
        final original = requested[symbol];
        if (original == null) continue;
        final rawPrice = row['lastPrice'] ?? row['c'] ?? row['last'];
        final price = double.tryParse(rawPrice?.toString() ?? '');
        if (price != null && price.isFinite && price > 0) {
          output[original] = price;
        }
      }
    }

    final missing = requested.entries
        .where((entry) => !output.containsKey(entry.value))
        .map((entry) => entry.value)
        .toList(growable: false);
    if (missing.isNotEmpty) {
      throw Exception('LBank برای این نمادها قیمت برنگرداند: ${missing.join(', ')}. نماد قرارداد خطی USDT را بررسی کن.');
    }
    return output;
  }

  static String _normalizeSymbol(String value) {
    var symbol = value.trim().toUpperCase().replaceAll(
      RegExp(r'[^A-Z0-9]'),
      '',
    );
    if (symbol.isEmpty) return '';
    if (!symbol.endsWith('USDT')) symbol = '${symbol}USDT';
    return symbol;
  }
}
