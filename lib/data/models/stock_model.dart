
class StockModel {
  final String symbol;
  final String companyName;
  final int pricePaise;
  final int previousClosePaise;

  const StockModel({
    required this.symbol,
    required this.companyName,
    required this.pricePaise,
    required this.previousClosePaise,
  });

  double get price => pricePaise / 100;

  int get changePaise => pricePaise - previousClosePaise;

  double get change =>
      changePaise / 100;

  double get changePercent =>
      previousClosePaise == 0
          ? 0
          : (changePaise / previousClosePaise) * 100;
}
