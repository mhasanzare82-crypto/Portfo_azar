import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:portfo_azar/features/trade_management/services/lbank_futures_service.dart';

void main() {
  test('sends the signal_trade POST protocol and parses USDT linear tickers', () async {
    late http.Request captured;
    final client = MockClient((request) async {
      captured = request;
      return http.Response(
        jsonEncode({
          'code': 200,
          'data': {
            'list': [
              {'s': 'BTCUSDT', 'c': '91234.50', 't': '1797000000000', 'p': '2.5'},
              {'s': 'ETHUSDT', 'c': '3100.25', 't': '1797000000001', 'p': '-1.2'},
              {'s': 'BTCUSD', 'c': '91234.50', 't': '1797000000000'},
              {'s': 'BADUSDT', 'c': '0', 't': '1797000000000'},
            ],
          },
        }),
        200,
      );
    });
    final service = LBankFuturesService(client: client);
    addTearDown(service.dispose);

    final result = await service.fetchAll();

    expect(captured.method, 'POST');
    expect(captured.url.host, 'openapi.lbank.com');
    expect(captured.url.path, '/api/v3/market/tickers-full');
    expect(captured.headers['Accept'], 'application/json');
    expect(captured.headers['Content-Type'], 'application/json');
    expect(int.tryParse(captured.headers['ex-timestamp'] ?? ''), isNotNull);
    expect(jsonDecode(captured.body), {'category': 'linear'});

    expect(result, hasLength(2));
    final btc = result.singleWhere((item) => item.symbol == 'BTCUSDT');
    expect(btc.lastPrice, 91234.50);
    expect(btc.priceTimestamp, 1797000000000);
    expect(btc.change24hPercent, 2.5);
  });

  test('rejects an empty ticker list instead of returning an empty snapshot', () async {
    final service = LBankFuturesService(
      client: MockClient((_) async => http.Response(
        jsonEncode({'code': 200, 'data': {'list': []}}),
        200,
      )),
    );
    addTearDown(service.dispose);

    expect(service.fetchAll(), throwsFormatException);
  });

  test('rejects non-success HTTP responses', () async {
    final service = LBankFuturesService(
      client: MockClient((_) async => http.Response('unavailable', 503)),
    );
    addTearDown(service.dispose);

    expect(service.fetchAll(), throwsException);
  });
}
