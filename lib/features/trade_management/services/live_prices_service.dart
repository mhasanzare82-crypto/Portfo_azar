import 'dart:convert';
import 'package:http/http.dart' as http;

class LivePricesService {
  static const _endpoint =
      'https://lbkperp.lbank.com/cfd/openApi/v1/pub/marketData';

  static Future<Map<String, double>> fetch(Set<String> symbols) async {
    final wanted = symbols
        .map((symbol) => symbol.trim().toUpperCase())
        .where((symbol) => symbol.isNotEmpty)
        .toSet();
    if (wanted.isEmpty) return {};

    final uri = Uri.parse(_endpoint)
        .replace(queryParameters: {'productGroup': 'SwapU'});
    final response = await http
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('LBank HTTP ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body);
    final output = <String, double>{};
    for (final symbol in wanted) {
      final row = _find(decoded, symbol);
      if (row == null) continue;
      final raw =
          row['lastPrice'] ?? row['last'] ?? row['price'] ?? row['close'];
      final price = double.tryParse(raw?.toString() ?? '');
      if (price != null && price.isFinite && price > 0) {
        output[symbol] = price;
      }
    }
    return output;
  }

  static Map<String, dynamic>? _find(dynamic node, String symbol) {
    if (node is List) {
      for (final item in node) {
        final found = _find(item, symbol);
        if (found != null) return found;
      }
    } else if (node is Map) {
      final map = Map<String, dynamic>.from(node);
      final rawSymbol = map['symbol'] ??
          map['s'] ??
          map['instrument'] ??
          map['contract'] ??
          map['contractCode'] ??
          map['instrumentId'];
      if (rawSymbol != null &&
          _normalizeSymbol(rawSymbol.toString()) == _normalizeSymbol(symbol)) {
        return map;
      }
      for (final value in map.values) {
        final found = _find(value, symbol);
        if (found != null) return found;
      }
    }
    return null;
  }

  static String _normalizeSymbol(String value) =>
      value.toUpperCase().replaceAll('_', '').replaceAll('-', '').trim();
}
