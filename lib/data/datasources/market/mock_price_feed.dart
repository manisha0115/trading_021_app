import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../domain/entities/price_tick.dart';
import '../../../domain/entities/stock.dart';

/// Single source of price data for the whole app.
///
/// All prices are integer paise. Day change is always measured against the
/// stock's previous close, while [PriceTick.direction] is relative to the
/// previous tick (used for the green/red flash).
class MockPriceFeed {
  static const int defaultTicksPerSecondPerStock = 1;
  static const int maxTicksPerSecondPerStock = 20;

  /// Price is kept inside +/-20% of previous close (like an exchange circuit).
  static const int _circuitPercent = 20;

  MockPriceFeed({
    required List<Stock> stocks,
    int ticksPerSecondPerStock = defaultTicksPerSecondPerStock,
    Random? random,
  })  : _random = random ?? Random(),
        _ticksPerSecondPerStock =
            ticksPerSecondPerStock.clamp(1, maxTicksPerSecondPerStock) {
    for (final stock in stocks) {
      _prices[stock.symbol] = stock.pricePaise;
      _previousClose[stock.symbol] = stock.previousClosePaise;
      _notifiers[stock.symbol] = ValueNotifier<PriceTick>(
        PriceTick(
          symbol: stock.symbol,
          pricePaise: stock.pricePaise,
          changePaise: stock.pricePaise - stock.previousClosePaise,
          changePercent: _percent(
            stock.pricePaise - stock.previousClosePaise,
            stock.previousClosePaise,
          ),
          timestamp: DateTime.now(),
          direction: PriceDirection.unchanged,
        ),
      );
    }
    _symbols = _prices.keys.toList(growable: false);
  }

  final Random _random;
  final Map<String, int> _prices = {};
  final Map<String, int> _previousClose = {};
  final Map<String, ValueNotifier<PriceTick>> _notifiers = {};
  late final List<String> _symbols;

  int _ticksPerSecondPerStock;
  final StreamController<PriceTick> _controller =
      StreamController<PriceTick>.broadcast();

  Timer? _timer;
  int _nextSymbolIndex = 0;

  int get ticksPerSecondPerStock => _ticksPerSecondPerStock;

  Stream<PriceTick> get ticks => _controller.stream;

  int? getPrice(String symbol) => _prices[symbol];

  Map<String, int> get currentPrices => Map.unmodifiable(_prices);

  /// Latest tick for [symbol]. Always current, so a screen that is rebuilt
  /// later never shows a stale price.
  ValueListenable<PriceTick> listenableFor(String symbol) {
    final notifier = _notifiers[symbol];
    if (notifier == null) {
      throw ArgumentError.value(symbol, 'symbol', 'Unknown stock symbol');
    }
    return notifier;
  }

  /// Changes the tick rate (ticks per second, per stock). Applies immediately.
  void setTickRate(int ticksPerSecondPerStock) {
    _ticksPerSecondPerStock =
        ticksPerSecondPerStock.clamp(1, maxTicksPerSecondPerStock);
    if (_timer != null) {
      stop();
      start();
    }
  }

  void start() {
    if (_timer != null || _symbols.isEmpty) return;

    final totalTicksPerSecond = _ticksPerSecondPerStock * _symbols.length;
    final interval = Duration(
      microseconds: max(1000, 1000000 ~/ totalTicksPerSecond),
    );

    _timer = Timer.periodic(interval, (_) => _emitNextTick());
  }

  void _emitNextTick() {
    if (_controller.isClosed) return;

    final symbol = _symbols[_nextSymbolIndex];
    _nextSymbolIndex = (_nextSymbolIndex + 1) % _symbols.length;

    final oldPrice = _prices[symbol]!;
    final close = _previousClose[symbol]!;

    // Random move of -0.10% .. +0.10% in integer basis points.
    final movementBps = _random.nextInt(21) - 10;
    var newPrice = oldPrice + (oldPrice * movementBps ~/ 10000);

    final lower = max(1, close * (100 - _circuitPercent) ~/ 100);
    final upper = close * (100 + _circuitPercent) ~/ 100;
    newPrice = newPrice.clamp(lower, upper);

    if (newPrice == oldPrice) return; // nothing changed, nothing to emit

    _prices[symbol] = newPrice;

    final tick = PriceTick(
      symbol: symbol,
      pricePaise: newPrice,
      changePaise: newPrice - close,
      changePercent: _percent(newPrice - close, close),
      timestamp: DateTime.now(),
      direction:
          newPrice > oldPrice ? PriceDirection.up : PriceDirection.down,
    );

    _notifiers[symbol]!.value = tick;
    _controller.add(tick);
  }

  static double _percent(int changePaise, int basePaise) =>
      basePaise == 0 ? 0 : changePaise / basePaise * 100;

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> dispose() async {
    stop();
    for (final notifier in _notifiers.values) {
      notifier.dispose();
    }
    await _controller.close();
  }
}
