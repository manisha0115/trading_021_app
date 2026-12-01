class Watchlist {
  final String id;
  final String name;
  final List<String> stockSymbols;
  final DateTime createdAt;

  const Watchlist({
    required this.id,
    required this.name,
    required this.stockSymbols,
    required this.createdAt,
  });

  Watchlist copyWith({
    String? name,
    List<String>? stockSymbols,
  }) {
    return Watchlist(
      id: id,
      name: name ?? this.name,
      stockSymbols: stockSymbols ?? this.stockSymbols,
      createdAt: createdAt,
    );
  }
}