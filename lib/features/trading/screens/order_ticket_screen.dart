
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/stock_constants.dart';
import '../../../data/services/market_provider.dart';
import '../controllers/trading_controller.dart';
import 'order_confirmation_screen.dart';

class OrderTicketScreen extends ConsumerStatefulWidget {
  final String symbol;

  const OrderTicketScreen({
    super.key,
    required this.symbol,
  });

  @override
  ConsumerState<OrderTicketScreen> createState() =>
      _OrderTicketScreenState();
}

class _OrderTicketScreenState
    extends ConsumerState<OrderTicketScreen> {
  final TextEditingController quantityController =
  TextEditingController(text: '1');

  String side = 'BUY';
  String? validationError;
  bool submitting = false;

  final formatter = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  int get quantity =>
      int.tryParse(quantityController.text.trim()) ?? 0;

  @override
  void dispose() {
    quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stockAsync = ref.watch(
      stockPriceProvider(widget.symbol),
    );

    final stock = stockAsync.value ??
        StockConstants.stocks.firstWhere(
              (e) => e.symbol == widget.symbol,
        );

    final tradingState = ref.watch(tradingProvider);

    final holding = tradingState.holdings
        .where((e) => e.symbol == widget.symbol)
        .firstOrNull;

    final orderValuePaise =
        stock.pricePaise * quantity;

    final insufficientBalance =
        side == 'BUY' &&
            orderValuePaise > tradingState.balancePaise;

    final insufficientHolding =
        side == 'SELL' &&
            (holding == null || quantity > holding.quantity);

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.symbol} Order'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _buildStockCard(stock),

            const SizedBox(height: 24),

            const Text(
              'Order Type',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: _sideButton('BUY', Colors.green),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _sideButton('SELL', Colors.red),
                ),
              ],
            ),

            const SizedBox(height: 24),

            const Text(
              'Quantity',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            TextField(
              controller: quantityController,
              keyboardType: TextInputType.number,
              onChanged: (_) {
                setState(() => validationError = null);
              },
              decoration: InputDecoration(
                hintText: 'Enter quantity',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixText: 'Shares',
              ),
            ),

            const SizedBox(height: 8),

            if (side == 'SELL')
              Text(
                'Available quantity: ${holding?.quantity ?? 0}',
                style: const TextStyle(color: Colors.grey),
              ),

            const SizedBox(height: 24),

            _buildSummary(
              'Current LTP',
              formatter.format(stock.price),
            ),

            const SizedBox(height: 12),

            _buildSummary(
              'Quantity',
              '$quantity',
            ),

            const Divider(height: 28),

            _buildSummary(
              'Estimated Order Value',
              formatter.format(orderValuePaise / 100),
              bold: true,
            ),

            const SizedBox(height: 16),

            _buildSummary(
              'Available Balance',
              formatter.format(
                tradingState.balancePaise / 100,
              ),
            ),

            if (validationError != null ||
                insufficientBalance ||
                insufficientHolding)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(
                  validationError ??
                      (insufficientBalance
                          ? 'Insufficient wallet balance.'
                          : 'Insufficient holding quantity.'),
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

            const SizedBox(height: 24),

            SizedBox(
              height: 52,
              child: FilledButton(
                onPressed: submitting
                    ? null
                    : () => _submitOrder(),
                style: FilledButton.styleFrom(
                  backgroundColor: side == 'BUY'
                      ? Colors.green
                      : Colors.red,
                ),
                child: submitting
                    ? const CircularProgressIndicator(
                  color: Colors.white,
                )
                    : Text(
                  'Place $side Order',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sideButton(String value, Color color) {
    final selected = side == value;

    return OutlinedButton(
      onPressed: () {
        setState(() {
          side = value;
          validationError = null;
        });
      },
      style: OutlinedButton.styleFrom(
        backgroundColor:
        selected ? color.withValues(alpha: 0.12) : null,
        foregroundColor: color,
        side: BorderSide(
          color: selected ? color : Colors.grey.shade300,
          width: selected ? 2 : 1,
        ),
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
      child: Text(
        value,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildStockCard(dynamic stock) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            const CircleAvatar(
              child: Icon(Icons.show_chart),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stock.symbol,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  Text(
                    stock.companyName,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
            Text(
              formatter.format(stock.price),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummary(
      String title,
      String value, {
        bool bold = false,
      }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title),
        Text(
          value,
          style: TextStyle(
            fontWeight: bold ? FontWeight.bold : FontWeight.w500,
            fontSize: bold ? 17 : 14,
          ),
        ),
      ],
    );
  }

  Future<void> _submitOrder() async {
    final qty = quantity;

    if (qty <= 0) {
      setState(() {
        validationError =
        'Enter a valid whole-number quantity greater than zero.';
      });
      return;
    }

    final feed = ref.read(marketFeedProvider);
    final latestStock = feed.getStock(widget.symbol);

    if (latestStock == null) {
      setState(() {
        validationError = 'Stock price is unavailable.';
      });
      return;
    }

    setState(() {
      submitting = true;
      validationError = null;
    });

    try {
      final result = await ref.read(tradingProvider.notifier)
          .placeOrder(
        symbol: widget.symbol,
        side: side,
        quantity: qty,
      );

      if (!mounted) return;

      if (!result.isSuccess) {
        setState(() {
          validationError = result.error;
          submitting = false;
        });
        return;
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => OrderConfirmationScreen(
            order: result.order!,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        submitting = false;
        validationError = 'Unable to place order. Please retry.';
      });
    }
  }
}
