
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/holding_model.dart';
import '../../../data/services/market_provider.dart';
import '../../trading/controllers/trading_controller.dart';
import '../widgets/portfolio_summary.dart';
import '../widgets/holding_tile.dart';

enum HoldingSort {
  pnl,
  symbol,
  currentValue,
}

class HoldingsScreen extends ConsumerStatefulWidget {
  const HoldingsScreen({super.key});

  @override
  ConsumerState<HoldingsScreen> createState() =>
      _HoldingsScreenState();
}

class _HoldingsScreenState
    extends ConsumerState<HoldingsScreen> {
  HoldingSort sortBy = HoldingSort.pnl;

  @override
  Widget build(BuildContext context) {
    final trading = ref.watch(tradingProvider);
    final holdings = trading.holdings;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Portfolio',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: holdings.isEmpty
          ? _emptyState()
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const PortfolioSummary(),

          const SizedBox(height: 24),

          Row(
            mainAxisAlignment:
            MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Your Holdings',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              PopupMenuButton<HoldingSort>(
                initialValue: sortBy,
                onSelected: (value) {
                  setState(() => sortBy = value);
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: HoldingSort.pnl,
                    child: Text('Sort by P&L'),
                  ),
                  PopupMenuItem(
                    value: HoldingSort.symbol,
                    child: Text('Sort by Symbol'),
                  ),
                  PopupMenuItem(
                    value: HoldingSort.currentValue,
                    child: Text('Sort by Current Value'),
                  ),
                ],
                child: const Row(
                  children: [
                    Icon(Icons.sort, size: 19),
                    SizedBox(width: 4),
                    Text('Sort'),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          HoldingsList(
            sortBy: sortBy,
            holdings: holdings,
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.account_balance_wallet_outlined,
              size: 75,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'No Holdings Yet',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Your purchased stocks will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

class HoldingsList extends ConsumerWidget {
  final HoldingSort sortBy;
  final List<HoldingModel> holdings;

  const HoldingsList({
    super.key,
    required this.sortBy,
    required this.holdings,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sorted = [...holdings];

    // Only subscribe to live prices when the selected
    // sorting method depends on current market prices.
    if (sortBy == HoldingSort.pnl ||
        sortBy == HoldingSort.currentValue) {
      final prices = <String, int>{};

      for (final holding in sorted) {
        final price = ref.watch(
          stockPriceProvider(holding.symbol),
        );

        prices[holding.symbol] =
            price.value?.pricePaise ??
                holding.averagePricePaise;
      }

      sorted.sort((a, b) {
        final priceA =
            prices[a.symbol] ?? a.averagePricePaise;
        final priceB =
            prices[b.symbol] ?? b.averagePricePaise;

        final valueA = a.quantity * priceA;
        final valueB = b.quantity * priceB;

        if (sortBy == HoldingSort.currentValue) {
          return valueB.compareTo(valueA);
        }

        final pnlA = valueA - a.investedValuePaise;
        final pnlB = valueB - b.investedValuePaise;

        return pnlB.compareTo(pnlA);
      });
    } else {
      sorted.sort(
            (a, b) => a.symbol.compareTo(b.symbol),
      );
    }

    return Column(
      children: sorted.map<Widget>((holding) {
        return HoldingTile(
          key: ValueKey(holding.symbol),
          holding: holding,
          formatter: PortfolioSummary.formatter,
        );
      }).toList(),
    );
  }
}
