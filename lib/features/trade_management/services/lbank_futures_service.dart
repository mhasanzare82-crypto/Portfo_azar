import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/market_symbol.dart';

/// Uses the exact LBank request protocol used by signal_trade.
class LBankFuturesService {
  static final Uri _endpoint = Uri.https(
    'openapi.lbank.com',
    '/api/v3/market/tickers-full',
  );

  static String normalizeSymbol(String value) {
    var symbol = value.trim().toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    if (symbol.isEmpty) return '';
    if (symbol.endsWith('SWAP')) {
      symbol = symbol.substring(0, symbol.length - 4);
    }
    if (!symbol.endsWith('USDT')) symbol = '${symbol}USDT';
    return symbol;
  }

  /// One POST request for the complete USDT-linear futures ticker list.
  /// Endpoint, headers, body, timestamp and timeout intentionally match
  /// signal_trade's LbankFuturesService.fetchAll().
  static Future<List<MarketSymbol>> fetchAll() async {
    final timestampNs = DateTime.now().microsecondsSinceEpoch * 1000;
    final response = await http.post(
      _endpoint,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'ex-timestamp': '$timestampNs',
      },
      body: jsonEncode({'category': 'linear'}),
    ).timeout(const Duration(seconds: 25));

    if (response.statusCode != 200) {
      throw Exception('LBank HTTP ${response.statusCode}');
    }

    final dynamic decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic> || decoded['code'] != 200) {
      throw const FormatException('پاسخ LBank معتبر نیست.');
    }

    final data = decoded['data'];
    final rows = data is Map<String, dynamic> ? data['list'] : null;
    if (rows is! List) {
      throw const FormatException('فهرست قراردادهای LBank موجود نیست.');
    }

    final receivedAt = DateTime.now();
    final bySymbol = <String, MarketSymbol>{};
    for (final item in rows) {
      if (item is! Map<String, dynamic>) continue;
      final rawSymbol = item['s'];
      if (rawSymbol is! String || !rawSymbol.toUpperCase().endsWith('USDT')) {
        continue;
      }

      final symbol = rawSymbol.toUpperCase();
      final price = double.tryParse('${item['c']}');
      if (price == null || !price.isFinite || price <= 0) continue;

      // signal_trade also reads the mark price from "m". The current
      // Portfo_jadid MarketSymbol model stores last price only.
      final markPrice = double.tryParse('${item['m']}');
      final timestamp = int.tryParse('${item['t']}');
      bySymbol[symbol] = MarketSymbol(
        symbol: symbol,
        lastPrice: price,
        priceTimestamp: timestamp ?? receivedAt.millisecondsSinceEpoch,
        change24hPercent: 0,
      );
      // Keep parsing the same market fields as signal_trade; markPrice is
      // intentionally not persisted because MarketSymbol has no such field.
      markPrice?.isFinite;
    }

    return bySymbol.values.toList(growable: false);
  }
}
