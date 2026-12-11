class MarketSymbol {
  final String symbol;
  final double lastPrice;
  final int priceTimestamp;
  final double change24hPercent;

  const MarketSymbol({
    required this.symbol,
    required this.lastPrice,
    required this.priceTimestamp,
    this.change24hPercent = 0,
  });

  Map<String, Object?> toMap() => {
    'symbol': symbol,
    'last_price': lastPrice,
    'price_timestamp': priceTimestamp,
    'change_24h_percent': change24hPercent,
    'is_active': 1,
    'updated_at': DateTime.now().toIso8601String(),
  };

  factory MarketSymbol.fromMap(Map<String, Object?> map) => MarketSymbol(
    symbol: map['symbol']?.toString() ?? '',
    lastPrice: (map['last_price'] as num?)?.toDouble() ?? 0,
    priceTimestamp: (map['price_timestamp'] as num?)?.toInt() ?? 0,
    change24hPercent: (map['change_24h_percent'] as num?)?.toDouble() ?? 0,
  );
}
