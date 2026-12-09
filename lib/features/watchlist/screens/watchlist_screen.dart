
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../trading/screens/order_ticket_screen.dart';
import '../../../data/models/watchlist_model.dart';
import '../controllers/watchlist_controller.dart';
import '../widgets/watchlist_stock_tile.dart';
import 'stock_picker_screen.dart';

class WatchlistScreen extends ConsumerStatefulWidget {
  const WatchlistScreen({super.key});

  @override
  ConsumerState<WatchlistScreen> createState() =>
      _WatchlistScreenState();
}

class _WatchlistScreenState
    extends ConsumerState<WatchlistScreen> {
  String? selectedWatchlistId;

  @override
  Widget build(BuildContext context) {
    final watchlists = ref.watch(watchlistProvider);

    if (watchlists.isEmpty) {
      return const Scaffold(
        body: Center(
          child: Text('Create your first watchlist'),
        ),
      );
    }

    final selected = watchlists.firstWhere(
          (item) => item.id == selectedWatchlistId,
      orElse: () => watchlists.first,
    );

    if (selectedWatchlistId != selected.id) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() => selectedWatchlistId = selected.id);
        }
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Watchlist',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: _createWatchlist,
            icon: const Icon(Icons.add),
            tooltip: 'Create watchlist',
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'rename') _renameWatchlist(selected);
              if (value == 'delete') _deleteWatchlist(selected);
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'rename',
                child: Text('Rename'),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Text('Delete'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 55,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: watchlists.length,
              itemBuilder: (context, index) {
                final list = watchlists[index];

                final active = selected.id == list.id;

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(list.name),
                    selected: active,
                    onSelected: (_) {
                      setState(() {
                        selectedWatchlistId = list.id;
                      });
                    },
                  ),
                );
              },
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${selected.name} (${selected.stockSymbols.length})',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                FilledButton.icon(
                  onPressed: () => _addStock(selected),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add Stock'),
                ),
              ],
            ),
          ),

          Expanded(
            child: selected.stockSymbols.isEmpty
                ? _emptyState()
                : ReorderableListView.builder(
              padding: const EdgeInsets.only(bottom: 20),
              itemCount: selected.stockSymbols.length,
              onReorder: (oldIndex, newIndex) {
                ref.read(watchlistProvider.notifier)
                    .reorderStocks(
                  selected.id,
                  oldIndex,
                  newIndex,
                );
              },
              itemBuilder: (context, index) {
                final symbol = selected.stockSymbols[index];

                return WatchlistStockTile(
                  key: ValueKey(symbol),
                  symbol: symbol,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => OrderTicketScreen(
                          symbol: symbol,
                        ),
                      ),
                    );
                  },
                  onRemove: () {
                    ref.read(watchlistProvider.notifier)
                        .removeStock(
                      selected.id,
                      symbol,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.star_border,
            size: 65,
            color: Colors.grey,
          ),
          const SizedBox(height: 12),
          const Text(
            'Your watchlist is empty',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Add stocks to track their live prices',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              final lists = ref.read(watchlistProvider);
              if (lists.isNotEmpty) _addStock(lists.first);
            },
            child: const Text('Add your first stock'),
          ),
        ],
      ),
    );
  }

  Future<void> _createWatchlist() async {
    final name = await _showNameDialog('Create Watchlist');

    if (name == null || name.trim().isEmpty) return;

    await ref.read(watchlistProvider.notifier)
        .createWatchlist(name);

    final lists = ref.read(watchlistProvider);

    if (mounted && lists.isNotEmpty) {
      setState(() {
        selectedWatchlistId = lists.last.id;
      });
    }
  }

  Future<void> _renameWatchlist(
      WatchlistModel watchlist,
      ) async {
    final name = await _showNameDialog(
      'Rename Watchlist',
      initialValue: watchlist.name,
    );

    if (name == null || name.trim().isEmpty) return;

    await ref.read(watchlistProvider.notifier)
        .renameWatchlist(watchlist.id, name);
  }

  Future<void> _deleteWatchlist(
      WatchlistModel watchlist,
      ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Watchlist?'),
        content: Text(
          'Are you sure you want to delete ${watchlist.name}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await ref.read(watchlistProvider.notifier)
        .deleteWatchlist(watchlist.id);

    final lists = ref.read(watchlistProvider);

    if (mounted && lists.isNotEmpty) {
      setState(() {
        selectedWatchlistId = lists.first.id;
      });
    }
  }

  Future<void> _addStock(WatchlistModel watchlist) async {
    final symbol = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => StockPickerScreen(
          selectedStocks: watchlist.stockSymbols,
        ),
      ),
    );

    if (symbol == null) return;

    await ref.read(watchlistProvider.notifier)
        .addStock(watchlist.id, symbol);
  }

  Future<String?> _showNameDialog(
      String title, {
        String initialValue = '',
      }) async {
    final controller = TextEditingController(
      text: initialValue,
    );

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 30,
          decoration: const InputDecoration(
            hintText: 'Enter watchlist name',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final name = controller.text.trim();

              if (name.isEmpty) return;

              Navigator.of(dialogContext).pop(name);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    // Wait until the dialog's closing animation completes.
    await Future.delayed(
      const Duration(milliseconds: 300),
    );

    controller.dispose();

    return result;
  }
}
