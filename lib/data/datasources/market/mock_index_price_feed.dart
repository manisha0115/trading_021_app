
import 'dart:async';
import 'dart:math';

import '../../../domain/entities/index_tick.dart';

class MockIndexPriceFeed {
  MockIndexPriceFeed._() {
    _prepareSession();
    _timer = Timer.periodic(
      const Duration(seconds: 1),
          (_) => _updatePrices(),
    );
  }

  static final MockIndexPriceFeed instance = MockIndexPriceFeed._();

  static const double niftyOpen = 26250.30;
  static const double sensexOpen = 85400.50;

  final _controller = StreamController<IndexTick>.broadcast();

  late Timer _timer;

  final Map<String, double> _prices = {
    'NIFTY 50': niftyOpen,
    'SENSEX': sensexOpen,
  };

  final Map<String, List<IndexTick>> _history = {
    'NIFTY 50': [],
    'SENSEX': [],
  };

  DateTime? _sessionDate;
  int _tickCount = 0;

  Stream<IndexTick> get updates => _controller.stream;

  // Use Indian Standard Time (UTC + 5:30).
  DateTime get _istNow =>
      DateTime.now().toUtc().add(const Duration(hours: 5, minutes: 30));

  bool get isMarketOpen {
    final now = _istNow;
    final isWeekday = now.weekday >= DateTime.monday &&
        now.weekday <= DateTime.friday;

    final minutes = now.hour * 60 + now.minute;
    const openMinutes = 9 * 60 + 15;
    const closeMinutes = 15 * 60 + 30;

    return isWeekday &&
        minutes >= openMinutes &&
        minutes < closeMinutes;
  }

  String get marketStatus {
    final now = _istNow;

    if (now.weekday == DateTime.saturday ||
        now.weekday == DateTime.sunday) {
      return 'Market Closed';
    }

    final minutes = now.hour * 60 + now.minute;

    if (minutes < 9 * 60 + 15) {
      return 'Market Not Open';
    }

    if (minutes >= 15 * 60 + 30) {
      return 'Market Closed';
    }

    return 'Market Open';
  }

  double getPrice(String symbol) => _prices[symbol] ?? 0;

  List<IndexTick> getHistory(String symbol) {
    return List.unmodifiable(_history[symbol] ?? []);
  }

  DateTime _getSessionDate(DateTime now) {
    var date = DateTime(now.year, now.month, now.day);

    // Before today's opening, show the previous trading session.
    if (now.hour * 60 + now.minute < 9 * 60 + 15) {
      date = date.subtract(const Duration(days: 1));
    }

    // Skip weekends.
    while (date.weekday == DateTime.saturday ||
        date.weekday == DateTime.sunday) {
      date = date.subtract(const Duration(days: 1));
    }

    return date;
  }

  void _prepareSession() {
    final now = _istNow;
    final session = _getSessionDate(now);

    if (_sessionDate == session) return;

    _sessionDate = session;
    _tickCount = 0;

    _history['NIFTY 50'] = [];
    _history['SENSEX'] = [];

    const openMinutes = 9 * 60 + 15;
    const closeMinutes = 15 * 60 + 30;

    final currentMinutes = now.year == session.year &&
        now.month == session.month &&
        now.day == session.day
        ? now.hour * 60 + now.minute
        : closeMinutes;

    final endMinutes = currentMinutes.clamp(openMinutes, closeMinutes);

    for (int minute = openMinutes; minute <= endMinutes; minute += 5) {
      final elapsed = minute - openMinutes;

      final nifty = niftyOpen +
          sin(elapsed / 38) * 35 +
          sin(elapsed / 11) * 12 +
          elapsed * 0.035;

      final sensex = sensexOpen +
          sin(elapsed / 38) * 110 +
          sin(elapsed / 11) * 38 +
          elapsed * 0.095;

      final time = DateTime(
        session.year,
        session.month,
        session.day,
        minute ~/ 60,
        minute % 60,
      );

      _history['NIFTY 50']!.add(
        IndexTick(
          symbol: 'NIFTY 50',
          price: nifty,
          timestamp: time,
        ),
      );

      _history['SENSEX']!.add(
        IndexTick(
          symbol: 'SENSEX',
          price: sensex,
          timestamp: time,
        ),
      );
    }

    _prices['NIFTY 50'] =
        _history['NIFTY 50']!.last.price;
    _prices['SENSEX'] =
        _history['SENSEX']!.last.price;
  }

  void _updatePrices() {
    final now = _istNow;

    // Refresh the chart when a new trading session begins.
    final session = _getSessionDate(now);
    if (_sessionDate != session) {
      _prepareSession();
    }

    if (!isMarketOpen) return;

    _tickCount++;

    final random = Random(
      now.millisecondsSinceEpoch ~/ 1000,
    );

    for (final symbol in ['NIFTY 50', 'SENSEX']) {
      final oldPrice = _prices[symbol]!;
      final movement = (random.nextDouble() - 0.48) *
          (symbol == 'NIFTY 50' ? 3.0 : 9.0);

      final newPrice = oldPrice + movement;
      _prices[symbol] = newPrice;

      final tick = IndexTick(
        symbol: symbol,
        price: newPrice,
        timestamp: now,
      );

      _controller.add(tick);

      // Keep the chart readable by adding a plotted point every 5 seconds.
      if (_tickCount % 5 == 0) {
        _history[symbol]!.add(tick);
      }
    }
  }

  void dispose() {
    _timer.cancel();
    _controller.close();
  }
}
