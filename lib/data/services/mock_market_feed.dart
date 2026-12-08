
import 'dart:async';
import 'dart:math';

import '../models/stock_model.dart';
import '../../core/constants/stock_constants.dart';

class MockMarketFeed {
  MockMarketFeed({
    this.tickInterval = const Duration(milliseconds: 100),
  });

  final Duration tickInterval;

  final Random _random = Random();

  final Map<String, StockModel> _prices = {};

  final Map<String, StreamController<StockModel>> _controllers = {};

  Timer? _timer;

  Map<String, StockModel> get prices =>
      Map.unmodifiable(_prices);

  StockModel? getStock(String symbol) => _prices[symbol];

  Stream<StockModel> streamFor(String symbol) {
    return _controllers.putIfAbsent(
      symbol,
          () => StreamController<StockModel>.broadcast(),
    ).stream;
  }

  void start() {
    if (_timer != null) return;

    for (final stock in StockConstants.stocks) {
      _prices[stock.symbol] = stock;
    }

    _timer = Timer.periodic(tickInterval, (_) {
      _generateTick();
    });
  }

  void _generateTick() {
    if (_prices.isEmpty) return;

    final stocks = _prices.values.toList();

    final stock = stocks[_random.nextInt(stocks.length)];

    final movement = _random.nextInt(201) - 100;

    final newPrice = max(
      100,
      stock.pricePaise + movement,
    );

    final updatedStock = StockModel(
      symbol: stock.symbol,
      companyName: stock.companyName,
      pricePaise: newPrice,
      previousClosePaise: stock.previousClosePaise,
    );

    _prices[stock.symbol] = updatedStock;

    _controllers[stock.symbol]?.add(updatedStock);
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;

    for (final controller in _controllers.values) {
      controller.close();
    }

    _controllers.clear();
  }
}
