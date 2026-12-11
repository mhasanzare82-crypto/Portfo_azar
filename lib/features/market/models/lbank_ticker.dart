class LBankTicker {
  final String symbol;
  final double lastPrice;
  final double? markPrice;
  final double? indexPrice;
  final double? change24h;
  final double? high24h;
  final double? low24h;
  final double? volume24h;
  final double? fundingRate;
  final DateTime updatedAt;

  const LBankTicker({
    required this.symbol,
    required this.lastPrice,
    this.markPrice,
    this.indexPrice,
    this.change24h,
    this.high24h,
    this.low24h,
    this.volume24h,
    this.fundingRate,
    required this.updatedAt,
  });

  static double? _number(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }

  factory LBankTicker.fromRest(Map<String, dynamic> json) {
    final rawTime = int.tryParse(json['ts']?.toString() ?? '');
    return LBankTicker(
      symbol: (json['symbol'] ?? '').toString().toUpperCase(),
      lastPrice: _number(json['lastPrice']) ?? 0,
      markPrice: _number(json['markPrice']),
      indexPrice: _number(json['indexPrice']),
      change24h: _number(json['price24hPcnt']),
      high24h: _number(json['highestPrice24']),
      low24h: _number(json['lowestPrice24']),
      volume24h: _number(json['volume24']),
      fundingRate: _number(json['fundingRate']),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        rawTime ?? DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }

  factory LBankTicker.fromWebSocket(Map<String, dynamic> json) {
    final rawTime = int.tryParse(json['t']?.toString() ?? '');
    return LBankTicker(
      symbol: (json['s'] ?? '').toString().toUpperCase(),
      lastPrice: _number(json['p']) ?? 0,
      markPrice: _number(json['m']),
      indexPrice: _number(json['i']),
      change24h: _number(json['c']),
      high24h: _number(json['h']),
      low24h: _number(json['l']),
      volume24h: _number(json['v']),
      fundingRate: _number(json['f']),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        rawTime ?? DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }
}
