
import 'dart:async';
import 'dart:math';

import '../../../domain/entities/price_tick.dart';
import '../../../domain/entities/stock.dart';

class MockPriceFeed {
  MockPriceFeed({
    required List<Stock> stocks,
    this.ticksPerSecondPerStock = 1,
  }) : _random = Random() {
    _prices = {
      for (final stock in stocks)
        stock.symbol: stock.pricePaise,
    };

    _previousPrices = Map.from(_prices);
    _symbols = _prices.keys.toList();
  }

  final Random _random;

  final int ticksPerSecondPerStock;

  late final List<String> _symbols;
  late final Map<String, int> _prices;
  late final Map<String, int> _previousPrices;

  final StreamController<PriceTick> _controller =
  StreamController<PriceTick>.broadcast();

  Timer? _timer;
  int _nextSymbolIndex = 0;

  Stream<PriceTick> get ticks => _controller.stream;

  int? getPrice(String symbol) => _prices[symbol];

  Map<String, int> get currentPrices => Map.unmodifiable(_prices);

  void start() {
    if (_timer != null || _symbols.isEmpty) return;

    final safeRate = max(1, ticksPerSecondPerStock);
    final totalTicksPerSecond = safeRate * _symbols.length;

    final interval = Duration(
      microseconds: max(1000, 1000000 ~/ totalTicksPerSecond),
    );

    _timer = Timer.periodic(interval, (_) {
      _emitNextTick();
    });
  }

  void _emitNextTick() {
    final symbol = _symbols[_nextSymbolIndex];
    _nextSymbolIndex = (_nextSymbolIndex + 1) % _symbols.length;

    final oldPrice = _prices[symbol]!;

    // Simulated movement: approximately -0.10% to +0.10%.
    final movement = _random.nextInt(21) - 10;

    final newPrice = max(
      1,
      oldPrice + (oldPrice * movement ~/ 10000),
    );

    _previousPrices[symbol] = oldPrice;
    _prices[symbol] = newPrice;

    final previousClose = oldPrice;

    final direction = newPrice > oldPrice
        ? PriceDirection.up
        : newPrice < oldPrice
        ? PriceDirection.down
        : PriceDirection.unchanged;

    _controller.add(
      PriceTick(
        symbol: symbol,
        pricePaise: newPrice,
        changePaise: newPrice - previousClose,
        changePercent: previousClose == 0
            ? 0
            : ((newPrice - previousClose) / previousClose) * 100,
        timestamp: DateTime.now(),
        direction: direction,
      ),
    );
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> dispose() async {
    stop();
    await _controller.close();
  }
}
