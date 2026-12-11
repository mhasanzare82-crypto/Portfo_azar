import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/market_symbol.dart';

/// LBank public USDT-linear futures ticker client.
/// Request construction and response parsing follow signal_trade's
/// LbankFuturesService.fetchAll() implementation.
class LBankFuturesService {
  LBankFuturesService({http.Client? client})
      : _client = client ?? http.Client();

  final http.Client _client;

  static final Uri _endpoint = Uri.https(
    'openapi.lbank.com',
    '/api/v3/market/tickers-full',
  );

  static String normalizeSymbol(String value) {
    var symbol = value
        .trim()
        .toUpperCase()
        .replaceAll(RegExp(r'[^A-Z0-9]'), '');
    if (symbol.isEmpty) return '';
    if (symbol.endsWith('SWAP')) {
      symbol = symbol.substring(0, symbol.length - 4);
    }
    if (!symbol.endsWith('USDT')) symbol = '${symbol}USDT';
    return symbol;
  }

  /// Fetches the complete linear futures ticker snapshot in one POST request.
  /// A failed or empty response is rejected so the caller can retain its
  /// previously persisted good snapshot.
  Future<List<MarketSymbol>> fetchAll() async {
    final timestampNs = DateTime.now().microsecondsSinceEpoch * 1000;
    final response = await _client.post(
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
    if (rows is! List || rows.isEmpty) {
      throw const FormatException('فهرست قراردادهای LBank موجود نیست یا خالی است.');
    }

    final receivedAt = DateTime.now();
    final bySymbol = <String, MarketSymbol>{};
    for (final item in rows) {
      if (item is! Map<String, dynamic>) continue;
      final rawSymbol = item['s'];
      if (rawSymbol is! String ||
          !rawSymbol.toUpperCase().endsWith('USDT')) {
        continue;
      }

      final symbol = rawSymbol.toUpperCase();
      final price = double.tryParse('${item['c']}');
      if (price == null || !price.isFinite || price <= 0) continue;

      final timestamp = int.tryParse('${item['t']}');
      final change = double.tryParse('${item['p'] ?? '0'}') ?? 0;
      bySymbol[symbol] = MarketSymbol(
        symbol: symbol,
        lastPrice: price,
        priceTimestamp: timestamp ?? receivedAt.millisecondsSinceEpoch,
        change24hPercent: change,
      );
    }

    if (bySymbol.isEmpty) {
      throw const FormatException(
        'پاسخ LBank دریافت شد اما هیچ قیمت معتبر USDT Futures در آن نبود.',
      );
    }

    return bySymbol.values.toList(growable: false);
  }

  void dispose() => _client.close();
}
