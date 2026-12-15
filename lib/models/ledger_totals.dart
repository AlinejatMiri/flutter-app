/// Aggregated numbers shown on the dashboard.
class LedgerTotals {
  const LedgerTotals({
    this.totalBought = 0,
    this.totalSold = 0,
    this.totalProfit = 0,
    this.totalUnits = 0,
    this.totalSoldUnits = 0,
    this.totalRemainingUnits = 0,
    this.totalStockValue = 0,
  });

  /// Cost of every unit that was bought.
  final double totalBought;

  /// Revenue from every unit that was sold.
  final double totalSold;

  /// Revenue minus the cost of the sold units.
  final double totalProfit;

  final int totalUnits;
  final int totalSoldUnits;
  final int totalRemainingUnits;

  /// Cost value of the units still in stock.
  final double totalStockValue;

  static const LedgerTotals empty = LedgerTotals();
}
