
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../data/models/watchlist_model.dart';
import '../../../data/services/storage_service.dart';

final watchlistProvider =
NotifierProvider<WatchlistController, List<WatchlistModel>>(
  WatchlistController.new,
);

class WatchlistController extends Notifier<List<WatchlistModel>> {
  final _uuid = const Uuid();

  @override
  List<WatchlistModel> build() {
    return _loadWatchlists();
  }

  List<WatchlistModel> _loadWatchlists() {
    final box = StorageService.watchlistBox;

    final saved = box.values.toList();

    if (saved.isEmpty) {
      final defaultList = WatchlistModel(
        id: 'default',
        name: 'My Watchlist',
        stockSymbols: ['RELIANCE', 'TCS', 'INFY'],
      );

      box.put(defaultList.id, defaultList.toJson());

      return [defaultList];
    }

    return saved.map((item) {
      return WatchlistModel.fromJson(
        Map<String, dynamic>.from(item),
      );
    }).toList();
  }

  Future<void> _save() async {
    final box = StorageService.watchlistBox;

    await box.clear();

    for (final watchlist in state) {
      await box.put(
        watchlist.id,
        watchlist.toJson(),
      );
    }
  }

  Future<void> createWatchlist(String name) async {
    if (name.trim().isEmpty) return;

    final newList = WatchlistModel(
      id: _uuid.v4(),
      name: name.trim(),
    );

    state = [...state, newList];

    await _save();
  }

  Future<void> renameWatchlist(
      String id,
      String newName,
      ) async {
    if (newName.trim().isEmpty) return;

    state = [
      for (final list in state)
        if (list.id == id)
          WatchlistModel(
            id: list.id,
            name: newName.trim(),
            stockSymbols: [...list.stockSymbols],
          )
        else
          list,
    ];

    await _save();
  }

  Future<void> deleteWatchlist(String id) async {
    if (state.length <= 1) return;

    state = state.where((list) => list.id != id).toList();

    await _save();
  }

  Future<void> addStock(
      String watchlistId,
      String symbol,
      ) async {
    final index = state.indexWhere(
          (list) => list.id == watchlistId,
    );

    if (index == -1) return;

    final list = state[index];

    if (list.stockSymbols.contains(symbol)) return;

    final updated = WatchlistModel(
      id: list.id,
      name: list.name,
      stockSymbols: [...list.stockSymbols, symbol],
    );

    state = [
      for (int i = 0; i < state.length; i++)
        if (i == index) updated else state[i],
    ];

    await _save();
  }

  Future<void> removeStock(
      String watchlistId,
      String symbol,
      ) async {
    final index = state.indexWhere(
          (list) => list.id == watchlistId,
    );

    if (index == -1) return;

    final list = state[index];

    final updated = WatchlistModel(
      id: list.id,
      name: list.name,
      stockSymbols: list.stockSymbols
          .where((stock) => stock != symbol)
          .toList(),
    );

    state = [
      for (int i = 0; i < state.length; i++)
        if (i == index) updated else state[i],
    ];

    await _save();
  }

  Future<void> reorderStocks(
      String watchlistId,
      int oldIndex,
      int newIndex,
      ) async {
    final index = state.indexWhere(
          (list) => list.id == watchlistId,
    );

    if (index == -1) return;

    final list = state[index];

    final stocks = [...list.stockSymbols];

    if (oldIndex < newIndex) {
      newIndex -= 1;
    }

    final item = stocks.removeAt(oldIndex);
    stocks.insert(newIndex, item);

    final updated = WatchlistModel(
      id: list.id,
      name: list.name,
      stockSymbols: stocks,
    );

    state = [
      for (int i = 0; i < state.length; i++)
        if (i == index) updated else state[i],
    ];

    await _save();
  }
}
