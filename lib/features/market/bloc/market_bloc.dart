
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/price_tick.dart';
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
      // Subscribe first so no price update is missed.
      await _priceSubscription?.cancel();

      _priceSubscription = marketRepository.priceUpdates.listen(
            (tick) {
          if (!isClosed) {
            add(PriceTickReceivedEvent(tick: tick));
          }
        },
      );

      // Read the latest prices from the shared feed.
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

      // Start only if the shared feed is not already running.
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
    emit(state.copyWith(
      searchQuery: event.query,
    ));
  }

  void _onChangeFilter(
      ChangeMarketFilterEvent event,
      Emitter<MarketState> emit,
      ) {
    emit(state.copyWith(
      filter: event.filter,
    ));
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

    emit(state.copyWith(
      watchlistSymbols: updated,
    ));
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

    // Update only the stock that received a price tick.
    final updatedStocks = List<Stock>.of(state.stocks);

    updatedStocks[index] = updatedStocks[index].copyWith(
      pricePaise: tick.pricePaise,
    );

    // Store the latest tick for its individual stock row.
    final updatedTicks = Map<String, PriceTick>.of(
      state.latestTicks,
    );

    updatedTicks[tick.symbol] = tick;

    emit(state.copyWith(
      stocks: updatedStocks,
      latestTicks: updatedTicks,
    ));
  }

  @override
  Future<void> close() async {
    // Cancel this screen's subscription only.
    await _priceSubscription?.cancel();

    // Do not stop the shared price feed here.
    return super.close();
  }
}
