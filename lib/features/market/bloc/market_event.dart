
import 'package:flutter/foundation.dart';

import '../../../domain/entities/price_tick.dart';
import 'market_state.dart';

@immutable
abstract class MarketEvent {}

class LoadMarketEvent extends MarketEvent {}

class SearchStocksEvent extends MarketEvent {
  final String query;

  SearchStocksEvent({required this.query});
}

class ChangeMarketFilterEvent extends MarketEvent {
  final MarketFilter filter;

  ChangeMarketFilterEvent({required this.filter});
}

class ToggleWatchlistEvent extends MarketEvent {
  final String symbol;

  ToggleWatchlistEvent({required this.symbol});
}

class PriceTickReceivedEvent extends MarketEvent {
  final PriceTick tick;

  PriceTickReceivedEvent({required this.tick});
}
