
import '../entities/holding.dart';
import '../entities/trade_order.dart';

abstract class TradingRepository {
  Future<int> getWalletBalance();

  Future<List<Holding>> getHoldings();

  Future<List<TradeOrder>> getOrders();

  Future<TradeOrder> placeOrder({
    required String symbol,
    required OrderSide side,
    required int quantity,
  });
}
