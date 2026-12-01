enum OrderSide {
  buy,
  sell,
}

enum OrderStatus {
  executed,
  rejected,
}

class TradeOrder {
  final String id;
  final String symbol;
  final OrderSide side;
  final int quantity;
  final int executionPricePaise;
  final int orderValuePaise;
  final OrderStatus status;
  final DateTime createdAt;

  const TradeOrder({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.executionPricePaise,
    required this.orderValuePaise,
    required this.status,
    required this.createdAt,
  });
}