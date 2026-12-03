
import 'package:equatable/equatable.dart';

import '../../../domain/entities/stock.dart';
import '../../../domain/entities/price_tick.dart';

enum MarketFilter {
  all,
  gainers,
  losers,
  watchlist,
}

class MarketState extends Equatable {
  final List<Stock> stocks;
  final Map<String, PriceTick> latestTicks;
  final bool isLoading;
  final String searchQuery;
  final MarketFilter filter;
  final Set<String> watchlistSymbols;
  final String? errorMessage;

  const MarketState({
    this.stocks = const [],
    this.latestTicks = const {},
    this.isLoading = false,
    this.searchQuery = '',
    this.filter = MarketFilter.all,
    this.watchlistSymbols = const {},
    this.errorMessage,
  });

  List<Stock> get visibleStocks {
    var result = stocks;

    if (filter == MarketFilter.gainers) {
      result = result.where((s) => s.changePaise > 0).toList();
    } else if (filter == MarketFilter.losers) {
      result = result.where((s) => s.changePaise < 0).toList();
    } else if (filter == MarketFilter.watchlist) {
      result = result
          .where((s) => watchlistSymbols.contains(s.symbol))
          .toList();
    }

    final query = searchQuery.toLowerCase().trim();

    if (query.isNotEmpty) {
      result = result.where((s) {
        return s.name.toLowerCase().contains(query) ||
            s.symbol.toLowerCase().contains(query);
      }).toList();
    }

    return result;
  }

  List<String> get visibleSymbols =>
      visibleStocks.map((s) => s.symbol).toList(growable: false);

  int get gainersCount => visibleStocks.where((s) => s.changePaise > 0).length;

  int get losersCount => visibleStocks.where((s) => s.changePaise < 0).length;

  MarketState copyWith({
    List<Stock>? stocks,
    Map<String, PriceTick>? latestTicks,
    bool? isLoading,
    String? searchQuery,
    MarketFilter? filter,
    Set<String>? watchlistSymbols,
    String? errorMessage,
    bool clearError = false,
  }) {
    return MarketState(
      stocks: stocks ?? this.stocks,
      latestTicks: latestTicks ?? this.latestTicks,
      isLoading: isLoading ?? this.isLoading,
      searchQuery: searchQuery ?? this.searchQuery,
      filter: filter ?? this.filter,
      watchlistSymbols: watchlistSymbols ?? this.watchlistSymbols,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    stocks,
    latestTicks,
    isLoading,
    searchQuery,
    filter,
    watchlistSymbols,
    errorMessage,
  ];
}
