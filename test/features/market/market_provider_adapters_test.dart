import 'package:flutter_test/flutter_test.dart';
import 'package:portfo_azar/features/market/models/market_quote.dart';
import 'package:portfo_azar/features/market/models/lbank_ticker.dart';
import 'package:portfo_azar/features/market/providers/market_provider_adapters.dart';

void main() {
  test('gateway exposes exactly the eleven configured market providers', () {
    final providers = createMarketProviderAdapters();
    expect(providers.map((provider) => provider.id).toSet(), {
      'biquote',
      'lbank',
      'coinmarketcap',
      'binance',
      'bybit',
      'okx',
      'kraken',
      'coinbase',
      'coingecko',
      'coinpaprika',
      'cryptocompare',
    });
    expect(providers, hasLength(11));
  });

  test('normalized quote preserves provider identity and original payload', () {
    final quote = MarketQuote.fromValues(
      providerId: 'binance',
      providerName: 'Binance',
      symbol: 'btcusdt',
      quoteAsset: 'USDT',
      price: 65000,
      raw: const {'lastPrice': '65000', 'tradeCount': 123},
    );

    expect(quote.symbol, 'BTCUSDT');
    expect(quote.baseAsset, 'BTC');
    expect(quote.quoteAsset, 'USDT');
    expect(quote.providerId, 'binance');
    expect(quote.raw['tradeCount'], 123);
  });
}
