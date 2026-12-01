enum PriceDirection {
  up,
  down,
  unchanged,
}

class PriceTick {
  final String symbol;
  final int pricePaise;
  final int changePaise;
  final double changePercent;
  final DateTime timestamp;
  final PriceDirection direction;

  const PriceTick({
    required this.symbol,
    required this.pricePaise,
    required this.changePaise,
    required this.changePercent,
    required this.timestamp,
    required this.direction,
  });
}