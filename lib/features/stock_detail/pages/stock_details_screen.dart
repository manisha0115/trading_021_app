
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../di/injection.dart';
import '../../../domain/entities/price_tick.dart';
import '../../../domain/entities/trade_order.dart';
import '../../../domain/repositories/market_repository.dart';
import '../../orders/pages/buy_sell_ticket_screen.dart';

class StockDetailsScreen extends StatelessWidget {
  final String symbol;

  const StockDetailsScreen({
    super.key,
    required this.symbol,
  });

  @override
  Widget build(BuildContext context) {
    final repository = getIt<MarketRepository>();

    final stocks = repository.getStocks().where(
          (stock) => stock.symbol == symbol,
    );

    if (stocks.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Stock Details')),
        body: const Center(child: Text('Stock not found')),
      );
    }

    final stock = stocks.first;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(stock.symbol),
        backgroundColor: Colors.white,
      ),
      body: StreamBuilder<PriceTick>(
        stream: repository.priceUpdates.where(
              (tick) => tick.symbol == symbol,
        ),
        builder: (context, snapshot) {
          final currentPricePaise =
              repository.currentPrices[symbol] ??
                  stock.pricePaise;

          final price = currentPricePaise / 100;
          final change = currentPricePaise -
              stock.previousClosePaise;
          final changePercent =
          stock.previousClosePaise == 0
              ? 0.0
              : change / stock.previousClosePaise * 100;

          final positive = change >= 0;

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(
                      stock.name,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '₹${price.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${positive ? '+' : ''}'
                          '₹${(change / 100).toStringAsFixed(2)}'
                          ' (${positive ? '+' : ''}'
                          '${changePercent.toStringAsFixed(2)}%)',
                      style: TextStyle(
                        color: positive
                            ? Colors.green
                            : Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 24),

                    const Text(
                      'Price Chart',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),

                    Container(
                      height: 260,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          const Row(
                            mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'DEMO PRICE HISTORY',
                                style: TextStyle(
                                  color: Colors.black54,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'NSE',
                                style: TextStyle(
                                  color: Colors.black54,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Expanded(
                            child: CustomPaint(
                              painter: CandleChartPainter(
                                seed: symbol.hashCode,
                              ),
                              child: const SizedBox.expand(),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),
                    const Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceAround,
                      children: [
                        _TimeButton(label: '1D', selected: true),
                        _TimeButton(label: '1W'),
                        _TimeButton(label: '1M'),
                        _TimeButton(label: '3M'),
                        _TimeButton(label: '1Y'),
                      ],
                    ),

                    const SizedBox(height: 24),
                    const Text(
                      'Market Information',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _infoRow('Exchange', stock.exchange),
                    _infoRow(
                      'Previous Close',
                      '₹${stock.previousClose.toStringAsFixed(2)}',
                    ),
                    _infoRow(
                      'Volume',
                      stock.volume.toString(),
                    ),
                    _infoRow('Symbol', stock.symbol),
                    const SizedBox(height: 20),
                    const Text(
                      'Prices and chart candles are simulated '
                          'for this assignment, not live exchange data.',
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(
                  16, 12, 16, 20,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.all(15),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  BuySellTicketScreen(
                                    symbol: symbol,
                                    side: OrderSide.sell,
                                  ),
                            ),
                          );
                        },
                        child: const Text('SELL'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.all(15),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  BuySellTicketScreen(
                                    symbol: symbol,
                                    side: OrderSide.buy,
                                  ),
                            ),
                          );
                        },
                        child: const Text('BUY'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  static Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.black54),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _TimeButton extends StatelessWidget {
  final String label;
  final bool selected;

  const _TimeButton({
    required this.label,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        color: selected ? Colors.blue : Colors.black54,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

class CandleChartPainter extends CustomPainter {
  final int seed;

  CandleChartPainter({required this.seed});

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(seed);
    const count = 30;

    final wickPaint = Paint()
      ..strokeWidth = 1.3;

    final bodyPaint = Paint()
      ..style = PaintingStyle.fill;

    double previous = size.height * 0.55;

    for (int i = 0; i < count; i++) {
      final movement = (random.nextDouble() - 0.48) * 28;
      final open = previous;
      final close = (open + movement)
          .clamp(10.0, size.height - 10.0)
          .toDouble();

      final high = math.max(open, close) -
          random.nextDouble() * 12;
      final low = math.min(open, close) +
          random.nextDouble() * 12;

      final x = (i + 0.5) * size.width / count;
      final color = close <= open
          ? Colors.green
          : Colors.red;

      wickPaint.color = color;
      bodyPaint.color = color;

      canvas.drawLine(
        Offset(x, high),
        Offset(x, low),
        wickPaint,
      );

      final top = math.min(open, close);
      final bottom = math.max(open, close);
      final candleHeight = math.max(3.0, bottom - top);

      canvas.drawRect(
        Rect.fromLTWH(
          x - 3,
          top,
          6,
          candleHeight,
        ),
        bodyPaint,
      );

      previous = close;
    }
  }

  @override
  bool shouldRepaint(covariant CandleChartPainter oldDelegate) {
    return oldDelegate.seed != seed;
  }
}
