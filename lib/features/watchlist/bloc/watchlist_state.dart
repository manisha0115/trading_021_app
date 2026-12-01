
import 'package:equatable/equatable.dart';

import '../../../domain/entities/stock.dart';
import '../../../domain/entities/watchlist.dart';

class WatchlistState extends Equatable {
  final List<Watchlist> watchlists;
  final List<Stock> stocks;
  final String? selectedWatchlistId;
  final bool isLoading;
  final String? errorMessage;

  const WatchlistState({
    this.watchlists = const [],
    this.stocks = const [],
    this.selectedWatchlistId,
    this.isLoading = false,
    this.errorMessage,
  });

  Watchlist? get selectedWatchlist {
    for (final watchlist in watchlists) {
      if (watchlist.id == selectedWatchlistId) {
        return watchlist;
      }
    }
    return watchlists.isEmpty ? null : watchlists.first;
  }

  List<Stock> get watchlistStocks {
    final selected = selectedWatchlist;

    if (selected == null) return [];

    return selected.stockSymbols
        .map((symbol) {
      for (final stock in stocks) {
        if (stock.symbol == symbol) return stock;
      }
      return null;
    })
        .whereType<Stock>()
        .toList();
  }

  WatchlistState copyWith({
    List<Watchlist>? watchlists,
    List<Stock>? stocks,
    String? selectedWatchlistId,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return WatchlistState(
      watchlists: watchlists ?? this.watchlists,
      stocks: stocks ?? this.stocks,
      selectedWatchlistId:
      selectedWatchlistId ?? this.selectedWatchlistId,
      isLoading: isLoading ?? this.isLoading,
      errorMessage:
      clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    watchlists,
    stocks,
    selectedWatchlistId,
    isLoading,
    errorMessage,
  ];
}
