/// محاسبه P&L مطابق فرمول PnlCalculator در Portfo_asli.
class CapitalPnlCalculator {
  static double netPnl({
    required String direction,
    required double entryPrice,
    required double exitPrice,
    required double volume,
    required double feePerHundred,
  }) {
    if (entryPrice <= 0 || exitPrice <= 0 || volume <= 0) return 0.0;

    final priceChange = direction == 'short'
        ? (entryPrice - exitPrice) / entryPrice
        : (exitPrice - entryPrice) / entryPrice;
    final grossPnl = volume * priceChange;
    final fee = feePerHundred > 0
        ? (volume / 100.0) * feePerHundred
        : 0.0;
    return grossPnl - fee;
  }
}
