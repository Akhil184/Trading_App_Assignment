
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../shared/widgets/price_flash_text.dart';
import '../../../core/constants/stock_constants.dart';
import '../../../data/models/holding_model.dart';
import '../../../data/services/market_provider.dart';
import '../../trading/screens/order_ticket_screen.dart';

class HoldingTile extends ConsumerWidget {
  final HoldingModel holding;
  final NumberFormat formatter;

  const HoldingTile({
    super.key,
    required this.holding,
    required this.formatter,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final priceAsync = ref.watch(
      stockPriceProvider(holding.symbol),
    );

    final initialStock = StockConstants.stocks.firstWhere(
          (stock) => stock.symbol == holding.symbol,
    );

    final currentPricePaise =
        priceAsync.value?.pricePaise ??
            ref.read(marketFeedProvider)
                .getStock(holding.symbol)
                ?.pricePaise ??
            initialStock.pricePaise;

    final invested = holding.investedValuePaise;

    final currentValue =
        holding.quantity * currentPricePaise;

    final pnl = currentValue - invested;

    final pnlPercent = invested == 0
        ? 0.0
        : pnl * 100 / invested;

    final positive = pnl >= 0;

    final color = positive ? Colors.green : Colors.red;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => OrderTicketScreen(
                symbol: holding.symbol,
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          holding.symbol,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${holding.quantity} shares',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.end,
                    children: [
                      PriceFlashText(
                        pricePaise: currentPricePaise,
                        formattedPrice: formatter.format(
                          currentPricePaise / 100,
                        ),
                        textStyle: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${positive ? '+' : ''}'
                            '${formatter.format(pnl / 100)}',
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const Divider(height: 22),

              Row(
                children: [
                  Expanded(
                    child: _detail(
                      'Avg. Cost',
                      formatter.format(
                        holding.averagePricePaise / 100,
                      ),
                    ),
                  ),
                  Expanded(
                    child: _detail(
                      'Invested',
                      formatter.format(invested / 100),
                    ),
                  ),
                  Expanded(
                    child: _detail(
                      'Current Value',
                      formatter.format(currentValue / 100),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Row(
                mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Returns',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    '${positive ? '+' : ''}'
                        '${pnlPercent.toStringAsFixed(2)}%',
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detail(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 10,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
