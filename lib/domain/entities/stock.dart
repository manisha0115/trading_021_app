class Stock {
  final String symbol;
  final String name;
  final String exchange;
  final int pricePaise;
  final int previousClosePaise;
  final int volume;

  const Stock({
    required this.symbol,
    required this.name,
    required this.exchange,
    required this.pricePaise,
    required this.previousClosePaise,
    required this.volume,
  });

  // Display/convenience values in rupees.
  double get price => pricePaise / 100;

  double get previousClose => previousClosePaise / 100;

  int get changePaise => pricePaise - previousClosePaise;

  double get change => changePaise / 100;

  double get changePercent {
    if (previousClosePaise == 0) return 0;
    return (changePaise / previousClosePaise) * 100;
  }

  Stock copyWith({
    int? pricePaise,
    int? previousClosePaise,
    int? volume,
  }) {
    return Stock(
      symbol: symbol,
      name: name,
      exchange: exchange,
      pricePaise: pricePaise ?? this.pricePaise,
      previousClosePaise:
      previousClosePaise ?? this.previousClosePaise,
      volume: volume ?? this.volume,
    );
  }
}