
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../domain/entities/holding.dart';
import '../../../domain/entities/trade_order.dart';
import '../../model/holding_model.dart';
import '../../model/trade_order_model.dart';

class LocalTradingDataSource {
  static const String _balanceKey = 'trading_wallet_balance_paise';
  static const String _holdingsKey = 'trading_holdings';
  static const String _ordersKey = 'trading_orders';

  // Demo starting wallet balance: ₹1,00,000.
  static const int initialBalancePaise = 10000000;

  Future<int> getWalletBalance() async {
    final prefs = await SharedPreferences.getInstance();

    if (!prefs.containsKey(_balanceKey)) {
      await prefs.setInt(_balanceKey, initialBalancePaise);
    }

    return prefs.getInt(_balanceKey) ?? initialBalancePaise;
  }

  Future<void> saveWalletBalance(int balancePaise) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_balanceKey, balancePaise);
  }

  Future<List<Holding>> getHoldings() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_holdingsKey);

    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }

    final List<dynamic> decoded = jsonDecode(jsonString);

    return decoded
        .map((item) => HoldingModel.fromJson(
      Map<String, dynamic>.from(item),
    ).toEntity())
        .toList();
  }

  Future<void> saveHoldings(List<Holding> holdings) async {
    final prefs = await SharedPreferences.getInstance();

    final models = holdings
        .map((holding) => HoldingModel.fromEntity(holding))
        .toList();

    await prefs.setString(
      _holdingsKey,
      jsonEncode(models.map((model) => model.toJson()).toList()),
    );
  }

  Future<List<TradeOrder>> getOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_ordersKey);

    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }

    final List<dynamic> decoded = jsonDecode(jsonString);

    return decoded
        .map((item) => TradeOrderModel.fromJson(
      Map<String, dynamic>.from(item),
    ).toEntity())
        .toList();
  }

  Future<void> saveOrders(List<TradeOrder> orders) async {
    final prefs = await SharedPreferences.getInstance();

    final models = orders
        .map((order) => TradeOrderModel.fromEntity(order))
        .toList();

    await prefs.setString(
      _ordersKey,
      jsonEncode(models.map((model) => model.toJson()).toList()),
    );
  }
}
