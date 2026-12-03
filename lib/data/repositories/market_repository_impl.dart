
import 'package:flutter/foundation.dart';

import '../../domain/entities/stock.dart';
import '../../domain/entities/price_tick.dart';
import '../../domain/repositories/market_repository.dart';
import '../datasources/local/mock_stock_data_source.dart';
import '../datasources/market/mock_price_feed.dart';

class MarketRepositoryImpl implements MarketRepository {
  final MockStockDataSource stockDataSource;
  final MockPriceFeed priceFeed;

  MarketRepositoryImpl({
    required this.stockDataSource,
    required this.priceFeed,
  });

  @override
  List<Stock> getStocks() {
    return stockDataSource
        .getStocks()
        .map((model) => model.toEntity())
        .toList();
  }

  @override
  Stream<PriceTick> get priceUpdates => priceFeed.ticks;

  @override
  Map<String, int> get currentPrices => priceFeed.currentPrices;

  @override
  ValueListenable<PriceTick> priceListenable(String symbol) =>
      priceFeed.listenableFor(symbol);

  @override
  int get ticksPerSecondPerStock => priceFeed.ticksPerSecondPerStock;

  @override
  void setTickRate(int ticksPerSecondPerStock) =>
      priceFeed.setTickRate(ticksPerSecondPerStock);

  @override
  void startPriceFeed() => priceFeed.start();

  @override
  void stopPriceFeed() => priceFeed.stop();
}
