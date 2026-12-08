
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/stock_model.dart';
import 'mock_market_feed.dart';

final marketFeedProvider = Provider<MockMarketFeed>((ref) {
  final feed = MockMarketFeed(
    tickInterval: const Duration(milliseconds: 200),
  );

  feed.start();

  ref.onDispose(feed.dispose);

  return feed;
});

final stockPriceProvider =
StreamProvider.family<StockModel?, String>(
      (ref, symbol) async* {
    final feed = ref.watch(marketFeedProvider);

    // Immediately provide the latest known price.
    yield feed.getStock(symbol);

    // Then listen for updates for this stock only.
    yield* feed.streamFor(symbol);
  },
);
