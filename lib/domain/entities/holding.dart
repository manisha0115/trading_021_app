class Holding {
  final String symbol;
  final int quantity;
  final int averagePricePaise;

  const Holding({
    required this.symbol,
    required this.quantity,
    required this.averagePricePaise,
  });

  int get investedValuePaise => quantity * averagePricePaise;

  Holding copyWith({
    int? quantity,
    int? averagePricePaise,
  }) {
    return Holding(
      symbol: symbol,
      quantity: quantity ?? this.quantity,
      averagePricePaise:
      averagePricePaise ?? this.averagePricePaise,
    );
  }
}