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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final feed = MockIndexPriceFeed.instance;
    final initialPrice = feed.getPrice(indexName);

    final openingPrice = indexName == 'NIFTY 50'
        ? MockIndexPriceFeed.niftyOpen
        : MockIndexPriceFeed.sensexOpen;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.primary,
                borderRadius: BorderRadius.circular(7),
              ),
              child: Text(
                '021',
                style: TextStyle(
                  color: colors.onPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                indexName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
            ),
          ],
        ),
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
          final change = currentPrice - openingPrice;
          final changePercent =
          openingPrice == 0 ? 0.0 : (change / openingPrice) * 100;
          final isPositive = change >= 0;
          final lineColor = isPositive ? Colors.green.shade700 : colors.error;
          final statusColor =
          feed.isMarketOpen ? Colors.green.shade700 : Colors.orange.shade800;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Price summary
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colors.outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'INDEX VALUE',
                            style: TextStyle(
                              color: colors.onSurfaceVariant,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.10),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.circle, size: 7, color: statusColor),
                                const SizedBox(width: 6),
                                Text(
                                  feed.marketStatus,
                                  style: TextStyle(
                                    color: statusColor,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        currentPrice.toStringAsFixed(2),
                        style: TextStyle(
                          color: colors.onSurface,
                          fontSize: 34,
                          height: 1.1,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            isPositive
                                ? Icons.trending_up_rounded
                                : Icons.trending_down_rounded,
                            color: lineColor,
                            size: 18,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '${isPositive ? '+' : ''}${change.toStringAsFixed(2)}  '
                                '(${isPositive ? '+' : ''}${changePercent.toStringAsFixed(2)}%)',
                            style: TextStyle(
                              color: lineColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            'NSE · INTRADAY',
                            style: TextStyle(
                              color: colors.onSurfaceVariant,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Chart
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colors.outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Intraday Performance',
                        style: TextStyle(
                          color: colors.onSurface,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Price movement during market hours',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 220,
                        width: double.infinity,
                        child: CustomPaint(
                          painter: _IndexChartPainter(
                            prices: points,
                            positive: isPositive,
                            gridColor: colors.outlineVariant,
                            lineColor: lineColor,
                          ),
                          child: const SizedBox.expand(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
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
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                Text(
                  'Market Session',
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colors.outlineVariant),
                  ),
                  child: Column(
                    children: [
                      _sessionRow(context, 'Market Opens', '9:15 AM'),
                      Divider(height: 1, color: colors.outlineVariant),
                      _sessionRow(context, 'Market Closes', '3:30 PM'),
                      Divider(height: 1, color: colors.outlineVariant),
                      _sessionRow(context, 'Trading Days', 'Monday – Friday'),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  static Widget _sessionRow(
      BuildContext context,
      String label,
      String value,
      ) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 13,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 13,
              fontWeight: FontWeight.w700,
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
      style: TextStyle(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
        fontSize: 9,
      ),
    );
  }
}

class _IndexChartPainter extends CustomPainter {
  final List<double> prices;
  final bool positive;
  final Color gridColor;
  final Color lineColor;

  _IndexChartPainter({
    required this.prices,
    required this.positive,
    required this.gridColor,
    required this.lineColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final chartRect = Rect.fromLTWH(
      4,
      8,
      size.width - 8,
      size.height - 16,
    );

    final gridPaint = Paint()
      ..color = gridColor.withOpacity(0.55)
      ..strokeWidth = 0.8;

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
          ((prices[i] - minPrice) / safeRange) * chartRect.height;

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final fillPath = Path.from(path)
      ..lineTo(chartRect.right, chartRect.bottom)
      ..lineTo(chartRect.left, chartRect.bottom)
      ..close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          colors: [
            lineColor.withOpacity(0.22),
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
        oldDelegate.positive != positive ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.lineColor != lineColor;
  }
}
