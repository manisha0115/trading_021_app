
import 'package:flutter/foundation.dart';

import '../entities/stock.dart';
import '../entities/price_tick.dart';

abstract class MarketRepository {
  // Get static stock list
  List<Stock> getStocks();

  // Listen to continuous price updates
  Stream<PriceTick> get priceUpdates;

  // Get current prices of all stocks
  Map<String, int> get currentPrices;

  // Always-current latest tick for one stock (bind rows to this by symbol).
  ValueListenable<PriceTick> priceListenable(String symbol);

  // Tick rate (ticks per second, per stock) - debug/stress setting.
  int get ticksPerSecondPerStock;

  void setTickRate(int ticksPerSecondPerStock);

  // Start mock price feed
  void startPriceFeed();

  // Stop mock price feed
  void stopPriceFeed();
}
