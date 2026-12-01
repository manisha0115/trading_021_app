
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/stock.dart';

import '../../../domain/repositories/market_repository.dart';
import 'market_event.dart';
import 'market_state.dart';

class MarketBloc extends Bloc<MarketEvent, MarketState> {
  final MarketRepository marketRepository;

  StreamSubscription? _priceSubscription;

  MarketBloc({
    required this.marketRepository,
  }) : super(const MarketState()) {
    on<LoadMarketEvent>(_onLoadMarket);
    on<SearchStocksEvent>(_onSearchStocks);
    on<ChangeMarketFilterEvent>(_onChangeFilter);
    on<ToggleWatchlistEvent>(_onToggleWatchlist);
    on<PriceTickReceivedEvent>(_onPriceTickReceived);
  }

  Future<void> _onLoadMarket(
      LoadMarketEvent event,
      Emitter<MarketState> emit,
      ) async {
    emit(state.copyWith(
      isLoading: true,
      clearError: true,
    ));

    try {
      final stocks = marketRepository.getStocks();
      final currentPrices = marketRepository.currentPrices;

      final updatedStocks = stocks.map((stock) {
        final price = currentPrices[stock.symbol];

        if (price == null) return stock;

        return stock.copyWith(pricePaise: price);
      }).toList();

      emit(state.copyWith(
        stocks: updatedStocks,
        isLoading: false,
        clearError: true,
      ));

      await _priceSubscription?.cancel();

      _priceSubscription = marketRepository.priceUpdates.listen(
            (tick) {
          if (!isClosed) {
            add(PriceTickReceivedEvent(tick: tick));
          }
        },
      );

      marketRepository.startPriceFeed();
    } catch (error) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: 'Unable to load market data: $error',
      ));
    }
  }

  void _onSearchStocks(
      SearchStocksEvent event,
      Emitter<MarketState> emit,
      ) {
    emit(state.copyWith(searchQuery: event.query));
  }

  void _onChangeFilter(
      ChangeMarketFilterEvent event,
      Emitter<MarketState> emit,
      ) {
    emit(state.copyWith(filter: event.filter));
  }

  void _onToggleWatchlist(
      ToggleWatchlistEvent event,
      Emitter<MarketState> emit,
      ) {
    final updated = Set<String>.from(state.watchlistSymbols);

    if (updated.contains(event.symbol)) {
      updated.remove(event.symbol);
    } else {
      updated.add(event.symbol);
    }

    emit(state.copyWith(watchlistSymbols: updated));
  }

  void _onPriceTickReceived(
      PriceTickReceivedEvent event,
      Emitter<MarketState> emit,
      ) {
    final tick = event.tick;

    final index = state.stocks.indexWhere(
          (stock) => stock.symbol == tick.symbol,
    );

    if (index == -1) return;

    final updatedStocks = List<Stock>.from(state.stocks);

    updatedStocks[index] = updatedStocks[index].copyWith(
      pricePaise: tick.pricePaise,
    );

    emit(state.copyWith(stocks: updatedStocks));
  }

  @override
  Future<void> close() async {
    await _priceSubscription?.cancel();

    // Keep the shared price feed running.
    return super.close();
  }
}
