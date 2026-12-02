
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/stock.dart';
import '../../../domain/entities/watchlist.dart';
import '../../../domain/entities/price_tick.dart';
import '../../../domain/repositories/market_repository.dart';
import '../../../domain/repositories/watchlist_repository.dart';
import 'watchlist_event.dart';
import 'watchlist_state.dart';

class WatchlistBloc extends Bloc<WatchlistEvent, WatchlistState> {
  final WatchlistRepository watchlistRepository;
  final MarketRepository marketRepository;

  StreamSubscription<PriceTick>? _priceSubscription;

  WatchlistBloc({
    required this.watchlistRepository,
    required this.marketRepository,
  }) : super(const WatchlistState()) {
    on<LoadWatchlistsEvent>(_onLoad);
    on<CreateWatchlistEvent>(_onCreate);
    on<RenameWatchlistEvent>(_onRename);
    on<DeleteWatchlistEvent>(_onDelete);
    on<SelectWatchlistEvent>(_onSelect);
    on<AddStockToWatchlistEvent>(_onAddStock);
    on<RemoveStockFromWatchlistEvent>(_onRemoveStock);
    on<ReorderWatchlistStocksEvent>(_onReorder);

    // Listen to shared market price updates.
    _priceSubscription = marketRepository.priceUpdates.listen(
      _onPriceUpdate,
    );
  }

  // Update stock price by symbol, never by list index.
  void _onPriceUpdate(PriceTick tick) {
    if (isClosed) return;

    final stockExists = state.stocks.any(
          (stock) => stock.symbol == tick.symbol,
    );

    if (!stockExists) return;

    final updatedStocks = state.stocks.map((stock) {
      if (stock.symbol == tick.symbol) {
        return stock.copyWith(
          pricePaise: tick.pricePaise,
        );
      }

      return stock;
    }).toList();

    emit(state.copyWith(stocks: updatedStocks));
  }

  Future<void> _onLoad(
      LoadWatchlistsEvent event,
      Emitter<WatchlistState> emit,
      ) async {
    emit(state.copyWith(
      isLoading: true,
      clearError: true,
    ));

    try {
      // Restore saved watchlists.
      final savedWatchlists =
      await watchlistRepository.getWatchlists();

      // Get latest prices from shared market feed.
      final currentPrices = marketRepository.currentPrices;

      final updatedStocks = marketRepository.getStocks().map((stock) {
        final price = currentPrices[stock.symbol];

        return price == null
            ? stock
            : stock.copyWith(pricePaise: price);
      }).toList();

      var watchlists = savedWatchlists;

      // Create an empty default watchlist for first-time users.
      if (watchlists.isEmpty) {
        watchlists = [
          Watchlist(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            name: 'My Watchlist',
            stockSymbols: [],
            createdAt: DateTime.now(),
          ),
        ];

        await watchlistRepository.saveWatchlists(watchlists);
      }

      emit(state.copyWith(
        stocks: updatedStocks,
        watchlists: watchlists,
        selectedWatchlistId: watchlists.first.id,
        isLoading: false,
        clearError: true,
      ));

      // Start the shared market feed.
      marketRepository.startPriceFeed();
    } catch (error) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: 'Unable to load watchlists: $error',
      ));
    }
  }

  // Save watchlists locally.
  Future<void> _save(
      List<Watchlist> watchlists,
      Emitter<WatchlistState> emit, {
        String? selectedId,
      }) async {
    await watchlistRepository.saveWatchlists(watchlists);

    emit(state.copyWith(
      watchlists: watchlists,
      selectedWatchlistId: selectedId,
      clearError: true,
    ));
  }

  // Create watchlist.
  Future<void> _onCreate(
      CreateWatchlistEvent event,
      Emitter<WatchlistState> emit,
      ) async {
    final name = event.name.trim();

    if (name.isEmpty) return;

    final watchlist = Watchlist(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name,
      stockSymbols: [],
      createdAt: DateTime.now(),
    );

    final updated = [
      ...state.watchlists,
      watchlist,
    ];

    await _save(
      updated,
      emit,
      selectedId: watchlist.id,
    );
  }

  // Rename watchlist.
  Future<void> _onRename(
      RenameWatchlistEvent event,
      Emitter<WatchlistState> emit,
      ) async {
    final name = event.newName.trim();

    if (name.isEmpty) return;

    final updated = state.watchlists.map((watchlist) {
      if (watchlist.id == event.id) {
        return watchlist.copyWith(name: name);
      }

      return watchlist;
    }).toList();

    await _save(updated, emit);
  }

  // Delete watchlist.
  Future<void> _onDelete(
      DeleteWatchlistEvent event,
      Emitter<WatchlistState> emit,
      ) async {
    if (state.watchlists.length <= 1) return;

    final updated = state.watchlists
        .where((watchlist) => watchlist.id != event.id)
        .toList();

    final selectedId = state.selectedWatchlistId == event.id
        ? updated.first.id
        : state.selectedWatchlistId;

    await _save(
      updated,
      emit,
      selectedId: selectedId,
    );
  }

  // Select watchlist.
  void _onSelect(
      SelectWatchlistEvent event,
      Emitter<WatchlistState> emit,
      ) {
    emit(state.copyWith(
      selectedWatchlistId: event.id,
    ));
  }

  // Add stock to selected watchlist.
  Future<void> _onAddStock(
      AddStockToWatchlistEvent event,
      Emitter<WatchlistState> emit,
      ) async {
    final selected = state.selectedWatchlist;

    if (selected == null) return;

    // Prevent duplicate stocks.
    if (selected.stockSymbols.contains(event.symbol)) return;

    // Only allow stocks from the available stock list.
    if (!state.stocks.any(
          (stock) => stock.symbol == event.symbol,
    )) {
      return;
    }

    final updated = state.watchlists.map((watchlist) {
      if (watchlist.id == selected.id) {
        return watchlist.copyWith(
          stockSymbols: [
            ...watchlist.stockSymbols,
            event.symbol,
          ],
        );
      }

      return watchlist;
    }).toList();

    await _save(updated, emit);
  }

  // Remove stock from selected watchlist.
  Future<void> _onRemoveStock(
      RemoveStockFromWatchlistEvent event,
      Emitter<WatchlistState> emit,
      ) async {
    final selected = state.selectedWatchlist;

    if (selected == null) return;

    final updated = state.watchlists.map((watchlist) {
      if (watchlist.id == selected.id) {
        return watchlist.copyWith(
          stockSymbols: watchlist.stockSymbols
              .where((symbol) => symbol != event.symbol)
              .toList(),
        );
      }

      return watchlist;
    }).toList();

    await _save(updated, emit);
  }

  // Reorder stocks.
  Future<void> _onReorder(
      ReorderWatchlistStocksEvent event,
      Emitter<WatchlistState> emit,
      ) async {
    final selected = state.selectedWatchlist;

    if (selected == null) return;

    final symbols = List<String>.from(
      selected.stockSymbols,
    );

    var newIndex = event.newIndex;

    if (newIndex > event.oldIndex) {
      newIndex--;
    }

    if (event.oldIndex < 0 ||
        event.oldIndex >= symbols.length ||
        newIndex < 0 ||
        newIndex >= symbols.length) {
      return;
    }

    final symbol = symbols.removeAt(event.oldIndex);

    symbols.insert(newIndex, symbol);

    final updated = state.watchlists.map((watchlist) {
      if (watchlist.id == selected.id) {
        return watchlist.copyWith(
          stockSymbols: symbols,
        );
      }

      return watchlist;
    }).toList();

    await _save(updated, emit);
  }

  // Cancel price stream subscription.
  @override
  Future<void> close() async {
    await _priceSubscription?.cancel();
    return super.close();
  }
}
