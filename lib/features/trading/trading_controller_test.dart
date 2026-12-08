
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import '../../core/constants/stock_constants.dart';
import '../../data/services/market_provider.dart';
import '../../data/services/mock_market_feed.dart';
import '../../data/services/storage_service.dart';
import 'controllers/trading_controller.dart';

void main() {
  late MockMarketFeed feed;
  late ProviderContainer container;
  late Directory tempDirectory;

  setUpAll(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'trading_test_',
    );

    Hive.init(tempDirectory.path);
    await Hive.openBox(StorageService.tradingBoxName);
  });

  setUp(() async {
    await StorageService.tradingBox.clear();

    feed = MockMarketFeed(
      tickInterval: const Duration(hours: 1),
    );

    feed.start();

    container = ProviderContainer(
      overrides: [
        marketFeedProvider.overrideWith((ref) => feed),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    feed.dispose();
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  group('TradingController tests', () {
    test('Initial wallet balance is correct', () {
      final state = container.read(tradingProvider);

      expect(state.balancePaise, 100000000);
      expect(state.holdings, isEmpty);
      expect(state.orders, isEmpty);
    });

    test('BUY order reduces wallet balance', () async {
      final stock = StockConstants.stocks.firstWhere(
            (e) => e.symbol == 'RELIANCE',
      );

      await container
          .read(tradingProvider.notifier)
          .placeOrder(
        symbol: 'RELIANCE',
        side: 'BUY',
        quantity: 2,
      );

      final state = container.read(tradingProvider);

      expect(
        state.balancePaise,
        100000000 - (stock.pricePaise * 2),
      );

      expect(state.holdings.length, 1);
      expect(state.holdings.first.symbol, 'RELIANCE');
      expect(state.holdings.first.quantity, 2);
      expect(state.orders.length, 1);
    });

    test('Buying same stock updates quantity and average cost',
            () async {
          final notifier = container.read(tradingProvider.notifier);

          await notifier.placeOrder(
            symbol: 'RELIANCE',
            side: 'BUY',
            quantity: 2,
          );

          await notifier.placeOrder(
            symbol: 'RELIANCE',
            side: 'BUY',
            quantity: 3,
          );

          final state = container.read(tradingProvider);

          expect(state.holdings.length, 1);
          expect(state.holdings.first.quantity, 5);
          expect(state.orders.length, 2);
        });

    test('SELL order increases wallet balance', () async {
      final notifier = container.read(tradingProvider.notifier);

      await notifier.placeOrder(
        symbol: 'RELIANCE',
        side: 'BUY',
        quantity: 5,
      );

      final balanceAfterBuy =
          container.read(tradingProvider).balancePaise;

      await notifier.placeOrder(
        symbol: 'RELIANCE',
        side: 'SELL',
        quantity: 2,
      );

      final state = container.read(tradingProvider);

      expect(state.balancePaise, greaterThan(balanceAfterBuy));
      expect(state.holdings.first.quantity, 3);
      expect(state.orders.length, 2);
    });

    test('Selling all shares removes the holding', () async {
      final notifier = container.read(tradingProvider.notifier);

      await notifier.placeOrder(
        symbol: 'RELIANCE',
        side: 'BUY',
        quantity: 2,
      );

      await notifier.placeOrder(
        symbol: 'RELIANCE',
        side: 'SELL',
        quantity: 2,
      );

      final state = container.read(tradingProvider);

      expect(state.holdings, isEmpty);
      expect(state.orders.length, 2);
    });

    test('Cannot sell more shares than owned', () async {
      final notifier = container.read(tradingProvider.notifier);

      await notifier.placeOrder(
        symbol: 'RELIANCE',
        side: 'BUY',
        quantity: 2,
      );

      final previousBalance =
          container.read(tradingProvider).balancePaise;

      await notifier.placeOrder(
        symbol: 'RELIANCE',
        side: 'SELL',
        quantity: 5,
      );

      final state = container.read(tradingProvider);

      expect(state.balancePaise, previousBalance);
      expect(state.holdings.first.quantity, 2);
      expect(state.orders.length, 1);
    });

    test('Cannot buy when wallet balance is insufficient',
            () async {
          await container
              .read(tradingProvider.notifier)
              .placeOrder(
            symbol: 'RELIANCE',
            side: 'BUY',
            quantity: 100,
          );

          final state = container.read(tradingProvider);

          expect(state.balancePaise, 100000000);
          expect(state.holdings, isEmpty);
          expect(state.orders, isEmpty);
        });

    test('Orders and holdings persist in Hive', () async {
      await container
          .read(tradingProvider.notifier)
          .placeOrder(
        symbol: 'RELIANCE',
        side: 'BUY',
        quantity: 2,
      );

      // Wait for Hive writes to finish.
      await StorageService.tradingBox.flush();

      container.dispose();

      final newContainer = ProviderContainer(
        overrides: [
          marketFeedProvider.overrideWith((ref) => feed),
        ],
      );

      addTearDown(newContainer.dispose);

      final restoredState = newContainer.read(tradingProvider);

      expect(restoredState.holdings.length, 1);
      expect(restoredState.holdings.first.quantity, 2);
      expect(restoredState.orders.length, 1);
    });
  });
}
