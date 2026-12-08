
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../data/models/holding_model.dart';
import '../../../data/models/order_model.dart';
import '../../../data/services/storage_service.dart';
import '../../../data/services/market_provider.dart';

class TradingState {
  final int balancePaise;
  final List<HoldingModel> holdings;
  final List<OrderModel> orders;

  const TradingState({
    required this.balancePaise,
    required this.holdings,
    required this.orders,
  });

  factory TradingState.initial() {
    return const TradingState(
      balancePaise: 100000000,
      holdings: [],
      orders: [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'balancePaise': balancePaise,
      'holdings': holdings.map((e) => e.toJson()).toList(),
      'orders': orders.map((e) => e.toJson()).toList(),
    };
  }

  factory TradingState.fromJson(Map<String, dynamic> json) {
    return TradingState(
      balancePaise: json['balancePaise'] as int,
      holdings: (json['holdings'] as List)
          .map((e) => HoldingModel.fromJson(
        Map<String, dynamic>.from(e),
      ))
          .toList(),
      orders: (json['orders'] as List)
          .map((e) => OrderModel.fromJson(
        Map<String, dynamic>.from(e),
      ))
          .toList(),
    );
  }
}

class OrderExecutionResult {
  final OrderModel? order;
  final String? error;

  const OrderExecutionResult.success(this.order)
      : error = null;

  const OrderExecutionResult.failure(this.error)
      : order = null;

  bool get isSuccess => order != null;
}

final tradingProvider =
NotifierProvider<TradingController, TradingState>(
  TradingController.new,
);

class TradingController extends Notifier<TradingState> {
  static const String _storageKey = 'trading_state';

  final Uuid _uuid = const Uuid();

  @override
  TradingState build() {
    final saved = StorageService.tradingBox.get(_storageKey);

    if (saved == null) {
      return TradingState.initial();
    }

    try {
      return TradingState.fromJson(
        Map<String, dynamic>.from(saved),
      );
    } catch (_) {
      return TradingState.initial();
    }
  }

  Future<void> _save() async {
    await StorageService.tradingBox.put(
      _storageKey,
      state.toJson(),
    );
  }

  HoldingModel? getHolding(String symbol) {
    for (final holding in state.holdings) {
      if (holding.symbol == symbol) {
        return holding;
      }
    }

    return null;
  }

  Future<OrderExecutionResult> placeOrder({
    required String symbol,
    required String side,
    required int quantity,
  }) async {
    if (quantity <= 0) {
      return const OrderExecutionResult.failure(
        'Quantity must be greater than zero.',
      );
    }

    if (side != 'BUY' && side != 'SELL') {
      return const OrderExecutionResult.failure(
        'Invalid order side.',
      );
    }

    final feed = ref.read(marketFeedProvider);
    final stock = feed.getStock(symbol);

    if (stock == null) {
      return const OrderExecutionResult.failure(
        'Current stock price is unavailable.',
      );
    }

    // Take a price snapshot at submission time.
    final executionPricePaise = stock.pricePaise;

    final orderValuePaise = executionPricePaise * quantity;

    final existingHolding = getHolding(symbol);

    if (side == 'BUY') {
      if (orderValuePaise > state.balancePaise) {
        return const OrderExecutionResult.failure(
          'Insufficient wallet balance.',
        );
      }

      final oldQuantity = existingHolding?.quantity ?? 0;

      final newQuantity = oldQuantity + quantity;

      final oldInvestment =
          existingHolding?.investedValuePaise ?? 0;

      final newInvestment =
          oldInvestment + orderValuePaise;

      // Round average cost to the nearest paise.
      final newAveragePrice =
          (newInvestment + newQuantity ~/ 2) ~/ newQuantity;

      final updatedHolding = HoldingModel(
        symbol: symbol,
        quantity: newQuantity,
        averagePricePaise: newAveragePrice,
      );

      final updatedHoldings = [
        ...state.holdings.where(
              (holding) => holding.symbol != symbol,
        ),
        updatedHolding,
      ];

      state = TradingState(
        balancePaise: state.balancePaise - orderValuePaise,
        holdings: updatedHoldings,
        orders: state.orders,
      );
    } else {
      if (existingHolding == null ||
          existingHolding.quantity < quantity) {
        return const OrderExecutionResult.failure(
          'Insufficient quantity available to sell.',
        );
      }

      final remainingQuantity =
          existingHolding.quantity - quantity;

      final updatedHoldings = state.holdings
          .where((holding) => holding.symbol != symbol)
          .toList();

      if (remainingQuantity > 0) {
        updatedHoldings.add(
          HoldingModel(
            symbol: symbol,
            quantity: remainingQuantity,
            averagePricePaise:
            existingHolding.averagePricePaise,
          ),
        );
      }

      state = TradingState(
        balancePaise: state.balancePaise + orderValuePaise,
        holdings: updatedHoldings,
        orders: state.orders,
      );
    }

    final order = OrderModel(
      id: _uuid.v4(),
      symbol: symbol,
      side: side,
      quantity: quantity,
      executionPricePaise: executionPricePaise,
      orderValuePaise: orderValuePaise,
      createdAt: DateTime.now(),
    );

    state = TradingState(
      balancePaise: state.balancePaise,
      holdings: state.holdings,
      orders: [order, ...state.orders],
    );

    await _save();

    return OrderExecutionResult.success(order);
  }
}
