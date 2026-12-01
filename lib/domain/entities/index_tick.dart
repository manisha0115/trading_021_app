
class IndexTick {
  final String symbol;
  final double price;
  final DateTime timestamp;

  const IndexTick({
    required this.symbol,
    required this.price,
    required this.timestamp,
  });
}