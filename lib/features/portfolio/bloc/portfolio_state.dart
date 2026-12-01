
import 'package:equatable/equatable.dart';

import '../../../domain/entities/holding.dart';
import 'portfolio_event.dart';

class PortfolioState extends Equatable {
  final List<Holding> holdings;
  final Map<String, int> currentPrices;
  final bool isLoading;
  final String? errorMessage;
  final PortfolioSort sort;

  const PortfolioState({
    this.holdings = const [],
    this.currentPrices = const {},
    this.isLoading = false,
    this.errorMessage,
    this.sort = PortfolioSort.profitLoss,
  });

  int priceFor(String symbol, int fallbackPaise) {
    return currentPrices[symbol] ?? fallbackPaise;
  }

  int get totalInvestedPaise {
    return holdings.fold(
      0,
          (total, holding) => total + holding.investedValuePaise,
    );
  }

  int get totalCurrentValuePaise {
    return holdings.fold(
      0,
          (total, holding) =>
      total + (holding.quantity * priceFor(
        holding.symbol,
        holding.averagePricePaise,
      )),
    );
  }

  int get totalProfitLossPaise {
    return totalCurrentValuePaise - totalInvestedPaise;
  }

  double get totalProfitLossPercent {
    if (totalInvestedPaise == 0) return 0;
    return totalProfitLossPaise / totalInvestedPaise * 100;
  }

  List<Holding> get sortedHoldings {
    final result = List<Holding>.from(holdings);

    switch (sort) {
      case PortfolioSort.profitLoss:
        result.sort((a, b) {
          final aPnl = a.quantity *
              (priceFor(a.symbol, a.averagePricePaise) -
                  a.averagePricePaise);
          final bPnl = b.quantity *
              (priceFor(b.symbol, b.averagePricePaise) -
                  b.averagePricePaise);
          return bPnl.compareTo(aPnl);
        });
      case PortfolioSort.symbol:
        result.sort((a, b) => a.symbol.compareTo(b.symbol));
      case PortfolioSort.currentValue:
        result.sort((a, b) {
          final aValue =
              a.quantity * priceFor(a.symbol, a.averagePricePaise);
          final bValue =
              b.quantity * priceFor(b.symbol, b.averagePricePaise);
          return bValue.compareTo(aValue);
        });
    }

    return result;
  }

  PortfolioState copyWith({
    List<Holding>? holdings,
    Map<String, int>? currentPrices,
    bool? isLoading,
    String? errorMessage,
    PortfolioSort? sort,
  }) {
    return PortfolioState(
      holdings: holdings ?? this.holdings,
      currentPrices: currentPrices ?? this.currentPrices,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      sort: sort ?? this.sort,
    );
  }

  @override
  List<Object?> get props => [
    holdings,
    currentPrices,
    isLoading,
    errorMessage,
    sort,
  ];
}
