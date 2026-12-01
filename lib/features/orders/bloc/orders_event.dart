
import 'package:equatable/equatable.dart';

enum OrdersFilter { all, buy, sell }

abstract class OrdersEvent extends Equatable {
  const OrdersEvent();

  @override
  List<Object?> get props => [];
}

class LoadOrdersEvent extends OrdersEvent {
  const LoadOrdersEvent();
}

class ChangeOrdersFilterEvent extends OrdersEvent {
  final OrdersFilter filter;

  const ChangeOrdersFilterEvent(this.filter);

  @override
  List<Object?> get props => [filter];
}
