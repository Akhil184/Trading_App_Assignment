
class OrderModel {
  final String id;
  final String symbol;
  final String side;
  final int quantity;
  final int executionPricePaise;
  final int orderValuePaise;
  final DateTime createdAt;

  const OrderModel({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.executionPricePaise,
    required this.orderValuePaise,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'symbol': symbol,
      'side': side,
      'quantity': quantity,
      'executionPricePaise': executionPricePaise,
      'orderValuePaise': orderValuePaise,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'],
      symbol: json['symbol'],
      side: json['side'],
      quantity: json['quantity'],
      executionPricePaise: json['executionPricePaise'],
      orderValuePaise: json['orderValuePaise'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
