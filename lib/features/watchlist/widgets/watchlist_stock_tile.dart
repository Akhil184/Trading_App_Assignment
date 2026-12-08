
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/stock_constants.dart';
import '../../../data/services/market_provider.dart';

class WatchlistStockTile extends ConsumerWidget {
  final String symbol;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const WatchlistStockTile({
    super.key,
    required this.symbol,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stockAsync = ref.watch(stockPriceProvider(symbol));

    final initialStock = StockConstants.stocks.firstWhere(
          (stock) => stock.symbol == symbol,
    );

    final stock = stockAsync.value ?? initialStock;

    final positive = stock.changePaise >= 0;

    final color = positive ? Colors.green : Colors.red;

    final formatter = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 2,
    );

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 5,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          child: Row(
            children: [
              const Icon(
                Icons.drag_indicator,
                color: Colors.grey,
              ),
              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stock.symbol,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      stock.companyName,
                      style: const TextStyle(
                        fontSize: 11,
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
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${positive ? '+' : ''}'
                        '${stock.change.toStringAsFixed(2)} '
                        '(${stock.changePercent.toStringAsFixed(2)}%)',
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),

              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'remove') onRemove();
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'remove',
                    child: Text('Remove stock'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
