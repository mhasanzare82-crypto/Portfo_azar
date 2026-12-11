import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/market_symbol.dart';

/// Public LBank V3 USDT-linear futures market data. No API key is required.
class LBankFuturesService {
  static const String _endpoint =
      'https://openapi.lbank.com/api/v3/market/tickers-full';

  static String normalizeSymbol(String value) {
    var symbol = value.trim().toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    if (symbol.isEmpty) return '';
    if (symbol.endsWith('SWAP')) symbol = symbol.substring(0, symbol.length - 4);
    if (!symbol.endsWith('USDT')) symbol = '${symbol}USDT';
    return symbol;
  }

  /// Fetches every currently published USDT-linear futures ticker in one request.
  /// A failed/partial response throws; callers must retain the last good snapshot.
  static Future<List<MarketSymbol>> fetchAll({int retries = 1}) async {
    Object? lastError;
    for (var attempt = 0; attempt <= retries; attempt++) {
      try {
        return await _fetchOnce();
      } catch (error) {
        lastError = error;
        if (attempt < retries) {
          await Future<void>.delayed(Duration(milliseconds: 700 * (attempt + 1)));
        }
      }
    }
    throw Exception('دریافت فهرست و قیمت‌های فیوچرز LBank ناموفق بود: $lastError');
  }

  static Future<List<MarketSymbol>> _fetchOnce() async {
    final response = await http.post(
      Uri.parse(_endpoint),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'ex-timestamp': (DateTime.now().microsecondsSinceEpoch * 1000).toString(),
      },
      body: jsonEncode({'category': 'linear'}),
    ).timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      final body = response.body;
      throw Exception('LBank HTTP ${response.statusCode}: ${body.substring(0, body.length < 300 ? body.length : 300)}');
    }

    final dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw const FormatException('پاسخ LBank یک JSON معتبر نیست.');
    }
    if (decoded is! Map) throw const FormatException('ساختار پاسخ LBank معتبر نیست.');
    final code = int.tryParse(decoded['code']?.toString() ?? '');
    if (code != null && code != 200) {
      throw Exception('LBank ${decoded['code']}: ${decoded['message'] ?? 'بدون پیام'}');
    }
    final data = decoded['data'];
    final rows = data is Map ? data['list'] : data;
    if (rows is! List || rows.isEmpty) {
      throw const FormatException('LBank هیچ نماد فیوچرز معتبری برنگرداند.');
    }

    final bySymbol = <String, MarketSymbol>{};
    for (final item in rows) {
      if (item is! Map) continue;
      final row = Map<String, dynamic>.from(item);
      final symbol = normalizeSymbol((row['s'] ?? row['symbol'] ?? '').toString());
      if (symbol.isEmpty || !symbol.endsWith('USDT')) continue;
      final priceText = (row['c'] ?? row['lastPrice'] ?? row['last'] ?? '').toString();
      final price = double.tryParse(priceText.replaceAll(',', ''));
      if (price == null || !price.isFinite || price <= 0) continue;
      final timestamp = int.tryParse((row['t'] ?? row['ts'] ?? '').toString())
          ?? DateTime.now().millisecondsSinceEpoch;
      final change = double.tryParse((row['p'] ?? row['price24hPcnt'] ?? '0').toString()) ?? 0;
      bySymbol[symbol] = MarketSymbol(
        symbol: symbol,
        lastPrice: price,
        priceTimestamp: timestamp,
        change24hPercent: change,
      );
    }
    if (bySymbol.isEmpty) {
      throw const FormatException('پاسخ LBank دریافت شد اما هیچ قیمت معتبر USDT Futures در آن نبود.');
    }
    return bySymbol.values.toList(growable: false);
  }
}
