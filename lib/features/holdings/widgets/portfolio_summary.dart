
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../data/services/market_provider.dart';
import '../../trading/controllers/trading_controller.dart';

class PortfolioSummary extends ConsumerWidget {
  const PortfolioSummary({super.key});

  static final formatter = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trading = ref.watch(tradingProvider);
    final holdings = trading.holdings;

    var invested = 0;
    var currentValue = 0;

    for (final holding in holdings) {
      final price = ref.watch(
        stockPriceProvider(holding.symbol),
      );

      final currentPrice =
          price.value?.pricePaise ??
              holding.averagePricePaise;

      invested += holding.investedValuePaise;
      currentValue += holding.quantity * currentPrice;
    }

    final pnl = currentValue - invested;

    final pnlPercent = invested == 0
        ? 0.0
        : pnl * 100 / invested;

    final positive = pnl >= 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF172554),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total Portfolio Value',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 8),
          Text(
            formatter.format(currentValue / 100),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 27,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Icon(
                positive
                    ? Icons.trending_up
                    : Icons.trending_down,
                color: positive
                    ? Colors.greenAccent
                    : Colors.redAccent,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${positive ? '+' : ''}'
                      '${formatter.format(pnl / 100)} '
                      '(${pnlPercent.toStringAsFixed(2)}%)',
                  style: TextStyle(
                    color: positive
                        ? Colors.greenAccent
                        : Colors.redAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Text(
                'Total P&L',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _item(
                  'Total Invested',
                  formatter.format(invested / 100),
                ),
              ),
              Expanded(
                child: _item(
                  'Current Value',
                  formatter.format(currentValue / 100),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _item(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}
