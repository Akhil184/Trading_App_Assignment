
import 'package:flutter/material.dart';

import '../../../core/constants/stock_constants.dart';

class StockPickerScreen extends StatelessWidget {
  final List<String> selectedStocks;

  const StockPickerScreen({
    super.key,
    required this.selectedStocks,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Stocks'),
      ),
      body: ListView.builder(
        itemCount: StockConstants.stocks.length,
        itemBuilder: (context, index) {
          final stock = StockConstants.stocks[index];

          final selected = selectedStocks.contains(
            stock.symbol,
          );

          return ListTile(
            title: Text(stock.symbol),
            subtitle: Text(stock.companyName),
            trailing: selected
                ? const Icon(
              Icons.check_circle,
              color: Colors.green,
            )
                : const Icon(Icons.add_circle_outline),
            onTap: () {
              if (selected) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Stock already added'),
                  ),
                );
                return;
              }

              Navigator.pop(context, stock.symbol);
            },
          );
        },
      ),
    );
  }
}
