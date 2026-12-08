
class WatchlistModel {
  final String id;
  String name;
  List<String> stockSymbols;

  WatchlistModel({
    required this.id,
    required this.name,
    List<String>? stockSymbols,
  }) : stockSymbols = stockSymbols ?? [];

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'stockSymbols': stockSymbols,
    };
  }

  factory WatchlistModel.fromJson(Map<String, dynamic> json) {
    return WatchlistModel(
      id: json['id'] as String,
      name: json['name'] as String,
      stockSymbols: List<String>.from(
        json['stockSymbols'] ?? [],
      ),
    );
  }
}
