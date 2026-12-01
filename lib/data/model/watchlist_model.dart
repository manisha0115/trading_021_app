
import '../../domain/entities/watchlist.dart';

class WatchlistModel {
  final String id;
  final String name;
  final List<String> stockSymbols;
  final DateTime createdAt;

  const WatchlistModel({
    required this.id,
    required this.name,
    required this.stockSymbols,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'stockSymbols': stockSymbols,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory WatchlistModel.fromJson(Map<String, dynamic> json) {
    return WatchlistModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      stockSymbols: List<String>.from(
        json['stockSymbols'] ?? [],
      ),
      createdAt: DateTime.tryParse(
        json['createdAt'] ?? '',
      ) ??
          DateTime.now(),
    );
  }

  factory WatchlistModel.fromEntity(Watchlist watchlist) {
    return WatchlistModel(
      id: watchlist.id,
      name: watchlist.name,
      stockSymbols: watchlist.stockSymbols,
      createdAt: watchlist.createdAt,
    );
  }

  Watchlist toEntity() {
    return Watchlist(
      id: id,
      name: name,
      stockSymbols: stockSymbols,
      createdAt: createdAt,
    );
  }
}
