
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/stock_constants.dart';
import '../../../../data/models/stock_model.dart';
import '../../../../data/services/market_provider.dart';

class MarketScreen extends ConsumerWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '021 Trading',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          const Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(
              Icons.circle,
              color: Colors.green,
              size: 12,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Market Overview',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Live market prices',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 20),

          ...StockConstants.stocks.map(
                (stock) => StockPriceTile(symbol: stock.symbol),
          ),
        ],
      ),
    );
  }
}

class StockPriceTile extends ConsumerWidget {
  final String symbol;

  const StockPriceTile({
    super.key,
    required this.symbol,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stockAsync = ref.watch(stockPriceProvider(symbol));

    final initialStock = StockConstants.stocks.firstWhere(
          (stock) => stock.symbol == symbol,
    );

    return stockAsync.when(
      data: (stock) => _buildTile(stock ?? initialStock),
      loading: () => _buildTile(initialStock),
      error: (_, __) => _buildTile(initialStock),
    );
  }

  Widget _buildTile(StockModel stock) {
    final isPositive = stock.changePaise >= 0;

    final color = isPositive ? Colors.green : Colors.red;

    final formatter = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 2,
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stock.symbol,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    stock.companyName,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatter.format(stock.price),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${isPositive ? '+' : ''}${stock.change.toStringAsFixed(2)} '
                      '(${stock.changePercent.toStringAsFixed(2)}%)',
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
