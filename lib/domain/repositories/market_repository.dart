
import '../entities/stock.dart';
import '../entities/price_tick.dart';

abstract class MarketRepository {
  // Get static stock list
  List<Stock> getStocks();

  // Listen to continuous price updates
  Stream<PriceTick> get priceUpdates;

  // Get current prices of all stocks
  Map<String, int> get currentPrices;

  // Start mock price feed
  void startPriceFeed();

  // Stop mock price feed
  void stopPriceFeed();
}
