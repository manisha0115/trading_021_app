
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/repositories/trading_repository.dart';
import '../../../domain/repositories/market_repository.dart';
import '../../../domain/entities/price_tick.dart';
import 'portfolio_event.dart';
import 'portfolio_state.dart';

class PortfolioBloc extends Bloc<PortfolioEvent, PortfolioState> {
  final TradingRepository tradingRepository;
  final MarketRepository marketRepository;

  StreamSubscription<PriceTick>? _priceSubscription;

  PortfolioBloc({
    required this.tradingRepository,
    required this.marketRepository,
  }) : super(const PortfolioState()) {
    on<LoadPortfolioEvent>(_onLoadPortfolio);
    on<ChangePortfolioSortEvent>(_onChangeSort);

    on<_PortfolioPriceUpdatedEvent>((event, emit) {
      final updatedPrices = Map<String, int>.from(state.currentPrices);
      updatedPrices[event.tick.symbol] = event.tick.pricePaise;

      emit(state.copyWith(currentPrices: updatedPrices));
    });
  }

  Future<void> _onLoadPortfolio(
      LoadPortfolioEvent event,
      Emitter<PortfolioState> emit,
      ) async {
    emit(state.copyWith(isLoading: true));

    try {
      final holdings = await tradingRepository.getHoldings();

      // Read the latest prices from the shared market feed.
      final prices = Map<String, int>.from(
        marketRepository.currentPrices,
      );

      emit(state.copyWith(
        holdings: holdings.where((holding) => holding.quantity > 0).toList(),
        currentPrices: prices,
        isLoading: false,
        errorMessage: null,
      ));

      // Subscribe once. Do not create another price feed here.
      await _priceSubscription?.cancel();

      _priceSubscription = marketRepository.priceUpdates.listen(
            (tick) => add(_PortfolioPriceUpdatedEvent(tick)),
        onError: (Object error) {
          addError(error);
        },
      );

      marketRepository.startPriceFeed();
    } catch (error) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: 'Unable to load portfolio. Please try again.',
      ));
    }
  }

  void _onChangeSort(
      ChangePortfolioSortEvent event,
      Emitter<PortfolioState> emit,
      ) {
    emit(state.copyWith(sort: event.sort));
  }

  @override
  Future<void> close() async {
    await _priceSubscription?.cancel();

    // Do not stop the shared feed; other screens use it.
    return super.close();
  }
}

class _PortfolioPriceUpdatedEvent extends PortfolioEvent {
  final PriceTick tick;

  const _PortfolioPriceUpdatedEvent(this.tick);

  @override
  List<Object?> get props => [tick.symbol, tick.pricePaise, tick.timestamp];
}
