
import 'package:hive_ce_flutter/hive_flutter.dart';

class StorageService {
  static const String watchlistBoxName = 'watchlists';
  static const String tradingBoxName = 'trading';

  static Future<void> init() async {
    await Hive.initFlutter();

    await Hive.openBox(watchlistBoxName);
    await Hive.openBox(tradingBoxName);
  }

  static Box get watchlistBox =>
      Hive.box(watchlistBoxName);

  static Box get tradingBox =>
      Hive.box(tradingBoxName);
}
