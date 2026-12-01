
import '../../domain/entities/trade_order.dart';

class TradeOrderModel {
  final String id;
  final String symbol;
  final String side;
  final int quantity;
  final int executionPricePaise;
  final int orderValuePaise;
  final String status;
  final String createdAt;

  const TradeOrderModel({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.executionPricePaise,
    required this.orderValuePaise,
    required this.status,
    required this.createdAt,
  });

  factory TradeOrderModel.fromEntity(TradeOrder order) {
    return TradeOrderModel(
      id: order.id,
      symbol: order.symbol,
      side: order.side.name,
      quantity: order.quantity,
      executionPricePaise: order.executionPricePaise,
      orderValuePaise: order.orderValuePaise,
      status: order.status.name,
      createdAt: order.createdAt.toIso8601String(),
    );
  }

  factory TradeOrderModel.fromJson(Map<String, dynamic> json) {
    return TradeOrderModel(
      id: json['id'] as String,
      symbol: json['symbol'] as String,
      side: json['side'] as String,
      quantity: json['quantity'] as int,
      executionPricePaise: json['executionPricePaise'] as int,
      orderValuePaise: json['orderValuePaise'] as int,
      status: json['status'] as String,
      createdAt: json['createdAt'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'symbol': symbol,
    'side': side,
    'quantity': quantity,
    'executionPricePaise': executionPricePaise,
    'orderValuePaise': orderValuePaise,
    'status': status,
    'createdAt': createdAt,
  };

  TradeOrder toEntity() {
    return TradeOrder(
      id: id,
      symbol: symbol,
      side: OrderSide.values.byName(side),
      quantity: quantity,
      executionPricePaise: executionPricePaise,
      orderValuePaise: orderValuePaise,
      status: OrderStatus.values.byName(status),
      createdAt: DateTime.parse(createdAt),
    );
  }
}
