
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/repositories/trading_repository.dart';
import 'orders_event.dart';
import 'orders_state.dart';

class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  final TradingRepository tradingRepository;

  OrdersBloc({
    required this.tradingRepository,
  }) : super(const OrdersState()) {
    on<LoadOrdersEvent>(_onLoadOrders);
    on<ChangeOrdersFilterEvent>(_onChangeFilter);
  }

  Future<void> _onLoadOrders(
      LoadOrdersEvent event,
      Emitter<OrdersState> emit,
      ) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));

    try {
      final orders = await tradingRepository.getOrders();

      emit(state.copyWith(
        orders: orders,
        isLoading: false,
        errorMessage: null,
      ));
    } catch (error) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: 'Unable to load order history. Please try again.',
      ));
    }
  }

  void _onChangeFilter(
      ChangeOrdersFilterEvent event,
      Emitter<OrdersState> emit,
      ) {
    emit(state.copyWith(filter: event.filter));
  }
}
