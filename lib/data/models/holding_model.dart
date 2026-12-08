
class HoldingModel {
  final String symbol;
  final int quantity;
  final int averagePricePaise;

  const HoldingModel({
    required this.symbol,
    required this.quantity,
    required this.averagePricePaise,
  });

  int get investedValuePaise => quantity * averagePricePaise;

  Map<String, dynamic> toJson() {
    return {
      'symbol': symbol,
      'quantity': quantity,
      'averagePricePaise': averagePricePaise,
    };
  }

  factory HoldingModel.fromJson(Map<String, dynamic> json) {
    return HoldingModel(
      symbol: json['symbol'],
      quantity: json['quantity'],
      averagePricePaise: json['averagePricePaise'],
    );
  }
}
