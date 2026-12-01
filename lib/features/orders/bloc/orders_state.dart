
import 'package:equatable/equatable.dart';

import '../../../domain/entities/trade_order.dart';
import 'orders_event.dart';

class OrdersState extends Equatable {
  final List<TradeOrder> orders;
  final bool isLoading;
  final String? errorMessage;
  final OrdersFilter filter;

  const OrdersState({
    this.orders = const [],
    this.isLoading = false,
    this.errorMessage,
    this.filter = OrdersFilter.all,
  });

  List<TradeOrder> get filteredOrders {
    final result = orders.where((order) {
      switch (filter) {
        case OrdersFilter.all:
          return true;
        case OrdersFilter.buy:
          return order.side == OrderSide.buy;
        case OrdersFilter.sell:
          return order.side == OrderSide.sell;
      }
    }).toList();

    result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return result;
  }

  int get executedCount => orders
      .where((order) => order.status == OrderStatus.executed)
      .length;

  int get rejectedCount => orders
      .where((order) => order.status == OrderStatus.rejected)
      .length;

  OrdersState copyWith({
    List<TradeOrder>? orders,
    bool? isLoading,
    String? errorMessage,
    OrdersFilter? filter,
  }) {
    return OrdersState(
      orders: orders ?? this.orders,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      filter: filter ?? this.filter,
    );
  }

  @override
  List<Object?> get props => [
    orders,
    isLoading,
    errorMessage,
    filter,
  ];
}
