
import 'dart:async';

import '../../domain/entities/holding.dart';
import '../../domain/entities/trade_order.dart';
import '../../domain/repositories/market_repository.dart';
import '../../domain/repositories/trading_repository.dart';
import '../datasources/local/local_trading_data_source.dart';

class TradingException implements Exception {
  final String message;

  const TradingException(this.message);

  @override
  String toString() => message;
}

class TradingRepositoryImpl implements TradingRepository {
  final LocalTradingDataSource localDataSource;
  final MarketRepository marketRepository;

  TradingRepositoryImpl({
    required this.localDataSource,
    required this.marketRepository,
  });

  @override
  Future<int> getWalletBalance() {
    return localDataSource.getWalletBalance();
  }

  @override
  Future<List<Holding>> getHoldings() {
    return localDataSource.getHoldings();
  }

  @override
  Future<List<TradeOrder>> getOrders() {
    return localDataSource.getOrders();
  }

  // Orders are executed one at a time. Without this, a double tap could read
  // the same balance twice and spend it twice (read-modify-write race).
  Future<void> _orderQueue = Future<void>.value();

  @override
  Future<TradeOrder> placeOrder({
    required String symbol,
    required OrderSide side,
    required int quantity,
  }) {
    final completer = Completer<TradeOrder>();
    _orderQueue = _orderQueue.then((_) async {
      try {
        completer.complete(
          await _executeOrder(symbol: symbol, side: side, quantity: quantity),
        );
      } catch (error, stack) {
        completer.completeError(error, stack);
      }
    });
    return completer.future;
  }

  Future<TradeOrder> _executeOrder({
    required String symbol,
    required OrderSide side,
    required int quantity,
  }) async {
    if (quantity <= 0) {
      throw const TradingException('Quantity must be greater than zero.');
    }

    final stock = marketRepository.getStocks().where(
          (item) => item.symbol == symbol,
    );

    if (stock.isEmpty) {
      throw const TradingException('Stock not found.');
    }

    // Read the latest price when the user submits the order.
    final pricePaise =
        marketRepository.currentPrices[symbol] ??
            stock.first.pricePaise;

    if (pricePaise <= 0) {
      throw const TradingException('Invalid stock price.');
    }

    final orderValuePaise = pricePaise * quantity;

    final balance = await getWalletBalance();
    final holdings = await getHoldings();
    final orders = await getOrders();

    final holdingIndex = holdings.indexWhere(
          (holding) => holding.symbol == symbol,
    );

    final existingHolding = holdingIndex == -1
        ? null
        : holdings[holdingIndex];

    if (side == OrderSide.buy && orderValuePaise > balance) {
      throw const TradingException('Insufficient wallet balance.');
    }

    if (side == OrderSide.sell &&
        (existingHolding == null ||
            quantity > existingHolding.quantity)) {
      throw const TradingException(
        'Insufficient shares available to sell.',
      );
    }

    final order = TradeOrder(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      symbol: symbol,
      side: side,
      quantity: quantity,
      executionPricePaise: pricePaise,
      orderValuePaise: orderValuePaise,
      status: OrderStatus.executed,
      createdAt: DateTime.now(),
    );

    if (side == OrderSide.buy) {
      final newBalance = balance - orderValuePaise;

      if (existingHolding == null) {
        holdings.add(
          Holding(
            symbol: symbol,
            quantity: quantity,
            averagePricePaise: pricePaise,
          ),
        );
      } else {
        final newQuantity = existingHolding.quantity + quantity;

        // Rounded (not truncated) weighted average, in paise.
        final newAveragePrice =
            (existingHolding.investedValuePaise +
                orderValuePaise +
                newQuantity ~/ 2) ~/
                newQuantity;

        holdings[holdingIndex] = existingHolding.copyWith(
          quantity: newQuantity,
          averagePricePaise: newAveragePrice,
        );
      }

      await localDataSource.saveWalletBalance(newBalance);
    } else {
      final remainingQuantity = existingHolding!.quantity - quantity;

      if (remainingQuantity == 0) {
        holdings.removeAt(holdingIndex);
      } else {
        holdings[holdingIndex] = existingHolding.copyWith(
          quantity: remainingQuantity,
        );
      }

      await localDataSource.saveWalletBalance(
        balance + orderValuePaise,
      );
    }

    orders.insert(0, order);

    await localDataSource.saveHoldings(holdings);
    await localDataSource.saveOrders(orders);

    return order;
  }
}
