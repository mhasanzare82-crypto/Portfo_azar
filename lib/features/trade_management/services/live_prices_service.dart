import 'dart:convert';
import 'package:http/http.dart' as http;

/// Public LBank V3 USDT linear-perpetual ticker service.
class LivePricesService {
  static const _endpoint = 'https://openapi.lbank.com/api/v3/market/tickers';
  static const _maxSymbolsPerRequest = 100;

  /// Returns prices keyed by the normalized symbols used by the app.
  /// Accepts BTCUSDT, BTC/USDT, BTC_USDT, or BTC.
  static Future<Map<String, double>> fetch(Set<String> symbols) async {
    final requested = <String, String>{};
    for (final raw in symbols) {
      final original = raw.trim().toUpperCase();
      if (original.isEmpty) continue;
      final normalized = _normalizeSymbol(original);
      if (normalized.isNotEmpty) requested.putIfAbsent(normalized, () => original);
    }
    if (requested.isEmpty) return <String, double>{};

    final entries = requested.entries.toList(growable: false);
    final output = <String, double>{};
    for (var start = 0; start < entries.length; start += _maxSymbolsPerRequest) {
      final end = (start + _maxSymbolsPerRequest < entries.length) ? start + _maxSymbolsPerRequest : entries.length;
      final batch = entries.sublist(start, end);
      final response = await http.post(
        Uri.parse(_endpoint),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'ex-timestamp': (DateTime.now().microsecondsSinceEpoch * 1000).toString(),
        },
        body: jsonEncode({'category':'linear','symbols':batch.map((entry)=>entry.key).toList(growable:false)}),
      ).timeout(const Duration(seconds:15));

      if (response.statusCode != 200) {
        final body = response.body;
        final excerpt = body.substring(0, body.length < 240 ? body.length : 240);
        throw Exception('LBank V3 HTTP ' + response.statusCode.toString() + ': ' + excerpt);
      }
      final dynamic decoded;
      try { decoded=jsonDecode(response.body); }
      on FormatException { throw const FormatException('پاسخ LBank قالب JSON معتبر ندارد.'); }
      if(decoded is! Map) throw const FormatException('ساختار پاسخ قیمت LBank معتبر نیست.');
      final code=int.tryParse(decoded['code']?.toString()??'');
      if(code!=null&&code!=200) {
        throw Exception('خطای LBank ' + decoded['code'].toString() + ': ' + (decoded['message']??'بدون پیام').toString());
      }
      final data=decoded['data'];
      final rows=data is Map?data['list']:data;
      if(rows is! List) throw const FormatException('فهرست قیمت‌ها در پاسخ LBank وجود ندارد.');

      for(final item in rows) {
        if(item is! Map) continue;
        final row=Map<String,dynamic>.from(item);
        final symbol=_normalizeSymbol((row['symbol']??row['s']??'').toString());
        final original=requested[symbol];
        if(original==null) continue;
        final rawPrice=row['lastPrice']??row['c']??row['last']??row['price'];
        final price=double.tryParse(rawPrice?.toString().replaceAll(',','')??'');
        if(price!=null&&price.isFinite&&price>0) output[original]=price;
      }
    }
    if(output.isEmpty) {
      throw FormatException('LBank پاسخ داد، اما برای نمادهای درخواستی قیمت معتبری برنگرداند: ' + requested.values.join(', '));
    }
    return output;
  }

  static String _normalizeSymbol(String value) {
    var symbol=value.trim().toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'),'');
    if(symbol.isEmpty)return '';
    if(symbol.endsWith('SWAP'))symbol=symbol.substring(0,symbol.length-4);
    if(!symbol.endsWith('USDT'))symbol=symbol + 'USDT';
    return symbol;
  }
}