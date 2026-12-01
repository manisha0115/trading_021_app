
import 'package:flutter/material.dart';

import '../../../data/datasources/market/mock_index_price_feed.dart';
import '../../../domain/entities/index_tick.dart';

class IndexDetailsScreen extends StatelessWidget {
  final String indexName;

  const IndexDetailsScreen({
    super.key,
    required this.indexName,
  });

  @override
  Widget build(BuildContext context) {
    final feed = MockIndexPriceFeed.instance;
    final initialPrice = feed.getPrice(indexName);

    return Scaffold(
      backgroundColor: const Color(0xFF101820),
      appBar: AppBar(
        backgroundColor: const Color(0xFF101820),
        foregroundColor: Colors.white,
        title: Text(indexName),
      ),
      body: StreamBuilder<IndexTick>(
        stream: feed.updates.where((tick) => tick.symbol == indexName),
        builder: (context, snapshot) {
          final history = feed.getHistory(indexName);
          final points = history.map((e) => e.price).toList();

          if (snapshot.hasData) {
            points.add(snapshot.data!.price);
          }

          final currentPrice = snapshot.data?.price ?? initialPrice;
          final change = currentPrice -
              (indexName == 'NIFTY 50'
                  ? MockIndexPriceFeed.niftyOpen
                  : MockIndexPriceFeed.sensexOpen);

          final changePercent = change /
              (indexName == 'NIFTY 50'
                  ? MockIndexPriceFeed.niftyOpen
                  : MockIndexPriceFeed.sensexOpen) *
              100;

          final isPositive = change >= 0;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  indexName,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 10),

                Text(
                  currentPrice.toStringAsFixed(2),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),

                Text(
                  '${isPositive ? '+' : ''}${change.toStringAsFixed(2)} '
                      '(${isPositive ? '+' : ''}${changePercent.toStringAsFixed(2)}%)',
                  style: TextStyle(
                    color: isPositive
                        ? Colors.greenAccent
                        : Colors.redAccent,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 18),

                Row(
                  children: [
                    Icon(
                      Icons.circle,
                      size: 10,
                      color: feed.isMarketOpen
                          ? Colors.greenAccent
                          : Colors.orangeAccent,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      feed.marketStatus,
                      style: TextStyle(
                        color: feed.isMarketOpen
                            ? Colors.greenAccent
                            : Colors.orangeAccent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    const Text(
                      'NSE • INTRADAY',
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                Container(
                  height: 280,
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF192630),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: CustomPaint(
                    painter: _IndexChartPainter(
                      prices: points,
                      positive: isPositive,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),

                const SizedBox(height: 12),

                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _TimeLabel('9:15'),
                    _TimeLabel('10:00'),
                    _TimeLabel('11:00'),
                    _TimeLabel('12:00'),
                    _TimeLabel('1:00'),
                    _TimeLabel('2:00'),
                    _TimeLabel('3:00'),
                    _TimeLabel('3:30'),
                  ],
                ),

                const SizedBox(height: 28),

                const Text(
                  'Market Session',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                _sessionRow('Market Opens', '9:15 AM'),
                _sessionRow('Market Closes', '3:30 PM'),
                _sessionRow('Trading Days', 'Monday – Friday'),

                const SizedBox(height: 20),

                const Text(
                  'Market Overview',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  static Widget _sessionRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70)),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeLabel extends StatelessWidget {
  final String value;

  const _TimeLabel(this.value);

  @override
  Widget build(BuildContext context) {
    return Text(
      value,
      style: const TextStyle(
        color: Colors.white54,
        fontSize: 9,
      ),
    );
  }
}

class _IndexChartPainter extends CustomPainter {
  final List<double> prices;
  final bool positive;

  _IndexChartPainter({
    required this.prices,
    required this.positive,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final chartRect = Rect.fromLTWH(
      8,
      8,
      size.width - 16,
      size.height - 16,
    );

    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.08)
      ..strokeWidth = 1;

    for (int i = 0; i <= 4; i++) {
      final y = chartRect.top + chartRect.height * i / 4;
      canvas.drawLine(
        Offset(chartRect.left, y),
        Offset(chartRect.right, y),
        gridPaint,
      );
    }

    if (prices.length < 2) return;

    final minPrice = prices.reduce((a, b) => a < b ? a : b);
    final maxPrice = prices.reduce((a, b) => a > b ? a : b);
    final range = maxPrice - minPrice;
    final safeRange = range == 0 ? 1.0 : range;

    final path = Path();

    for (int i = 0; i < prices.length; i++) {
      final x = chartRect.left +
          (chartRect.width * i / (prices.length - 1));

      final y = chartRect.bottom -
          ((prices[i] - minPrice) / safeRange) *
              chartRect.height;

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final lineColor =
    positive ? Colors.greenAccent : Colors.redAccent;

    final fillPath = Path.from(path)
      ..lineTo(chartRect.right, chartRect.bottom)
      ..lineTo(chartRect.left, chartRect.bottom)
      ..close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          colors: [
            lineColor.withOpacity(0.25),
            lineColor.withOpacity(0.01),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(chartRect),
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = lineColor
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    final lastPrice = prices.last;
    final lastY = chartRect.bottom -
        ((lastPrice - minPrice) / safeRange) * chartRect.height;

    canvas.drawCircle(
      Offset(chartRect.right, lastY),
      4,
      Paint()..color = lineColor,
    );
  }

  @override
  bool shouldRepaint(covariant _IndexChartPainter oldDelegate) {
    return oldDelegate.prices != prices ||
        oldDelegate.positive != positive;
  }
}
