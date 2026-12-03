
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../di/injection.dart';
import '../../../domain/entities/price_tick.dart';
import '../../../domain/entities/trade_order.dart';
import '../../../domain/repositories/market_repository.dart';
import '../../orders/pages/buy_sell_ticket_screen.dart';

class StockDetailsScreen extends StatefulWidget {
  final String symbol;

  const StockDetailsScreen({
    super.key,
    required this.symbol,
  });

  @override
  State<StockDetailsScreen> createState() =>
      _StockDetailsScreenState();
}

class _StockDetailsScreenState extends State<StockDetailsScreen> {
  String selectedTimeframe = '1D';

  @override
  Widget build(BuildContext context) {
    final repository = getIt<MarketRepository>();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final stocks = repository.getStocks().where(
          (stock) => stock.symbol == widget.symbol,
    );

    if (stocks.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Stock Details'),
        ),
        body: const Center(
          child: Text('Stock not found'),
        ),
      );
    }

    final stock = stocks.first;

    final buyColor = isDark
        ? const Color(0xFF4A90D9)
        : colors.primary;

    final sellColor = isDark
        ? const Color(0xFFCF625D)
        : const Color(0xFFBA1A1A);

    final profitColor = isDark
        ? const Color(0xFF69A9E8)
        : const Color(0xFF16834A);

    final lossColor = isDark
        ? const Color(0xFFFF8585)
        : const Color(0xFFBA1A1A);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Stock Details',
          style: TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        elevation: 0,
        centerTitle: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            color: colors.outlineVariant,
          ),
        ),
      ),
      body: StreamBuilder<PriceTick>(
        stream: repository.priceUpdates.where(
              (tick) => tick.symbol == widget.symbol,
        ),
        builder: (context, snapshot) {
          final currentPricePaise =
              repository.currentPrices[widget.symbol] ??
                  stock.pricePaise;

          final price = currentPricePaise / 100;

          final change =
              currentPricePaise - stock.previousClosePaise;

          final changePercent = stock.previousClosePaise == 0
              ? 0.0
              : change / stock.previousClosePaise * 100;

          final positive = change >= 0;
          final priceColor = positive ? profitColor : lossColor;

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    16,
                    12,
                    16,
                    20,
                  ),
                  children: [
                    // Stock overview card
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: colors.outlineVariant.withOpacity(0.5),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                height: 46,
                                width: 46,
                                decoration: BoxDecoration(
                                  color: colors.primary.withOpacity(0.10),
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                child: Icon(
                                  Icons.show_chart_rounded,
                                  color: colors.primary,
                                  size: 27,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      stock.symbol,
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w800,
                                        color: colors.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      stock.name,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.primary.withOpacity(0.10),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  stock.exchange,
                                  style: TextStyle(
                                    color: colors.primary,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Current Market Price',
                            style: TextStyle(
                              fontSize: 12,
                              color: colors.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '₹${price.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.8,
                              color: colors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Icon(
                                positive
                                    ? Icons.trending_up_rounded
                                    : Icons.trending_down_rounded,
                                color: priceColor,
                                size: 18,
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  '${positive ? '+' : ''}'
                                      '₹${(change / 100).toStringAsFixed(2)}'
                                      ' (${positive ? '+' : ''}'
                                      '${changePercent.toStringAsFixed(2)}%)',
                                  style: TextStyle(
                                    color: priceColor,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Today',
                                style: TextStyle(
                                  color: colors.onSurfaceVariant,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 22),

                    // Price chart heading
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Price Chart',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: colors.onSurface,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: colors.primary.withOpacity(0.10),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'SIMULATED',
                            style: TextStyle(
                              color: colors.primary,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Chart card
                    Container(
                      height: 260,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: colors.outlineVariant.withOpacity(0.5),
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'DEMO PRICE HISTORY · $selectedTimeframe',
                                style: TextStyle(
                                  color: colors.onSurfaceVariant,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              Icon(
                                Icons.bar_chart_rounded,
                                color: colors.primary,
                                size: 19,
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Expanded(
                            child: CustomPaint(
                              painter: CandleChartPainter(
                                seed: widget.symbol.hashCode ^
                                selectedTimeframe.hashCode,
                                timeframe: selectedTimeframe,
                                gridColor: colors.outlineVariant,
                                upColor: profitColor,
                                downColor: lossColor,
                              ),
                              child: const SizedBox.expand(),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Interactive timeframe options
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: colors.outlineVariant.withOpacity(0.5),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceAround,
                        children: [
                          '1D',
                          '1W',
                          '1M',
                          '3M',
                          '1Y',
                        ].map((range) {
                          return _TimeButton(
                            label: range,
                            selected: selectedTimeframe == range,
                            onTap: () {
                              setState(() {
                                selectedTimeframe = range;
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Market information
                    Text(
                      'Market Information',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 12),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: colors.outlineVariant.withOpacity(0.5),
                        ),
                      ),
                      child: Column(
                        children: [
                          _infoRow(
                            context,
                            Icons.account_balance_outlined,
                            'Exchange',
                            stock.exchange,
                          ),
                          Divider(
                            height: 1,
                            color: colors.outlineVariant.withOpacity(0.5),
                          ),
                          _infoRow(
                            context,
                            Icons.currency_rupee_rounded,
                            'Previous Close',
                            '₹${stock.previousClose.toStringAsFixed(2)}',
                          ),
                          Divider(
                            height: 1,
                            color: colors.outlineVariant.withOpacity(0.5),
                          ),
                          _infoRow(
                            context,
                            Icons.bar_chart_rounded,
                            'Volume',
                            stock.volume.toString(),
                          ),
                          Divider(
                            height: 1,
                            color: colors.outlineVariant.withOpacity(0.5),
                          ),
                          _infoRow(
                            context,
                            Icons.tag_rounded,
                            'Symbol',
                            stock.symbol,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),
                  ],
                ),
              ),

              // Bottom BUY / SELL actions
              Container(
                padding: const EdgeInsets.fromLTRB(
                  16,
                  12,
                  16,
                  20,
                ),
                decoration: BoxDecoration(
                  color: colors.surface,
                  border: Border(
                    top: BorderSide(
                      color: colors.outlineVariant.withOpacity(0.5),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: sellColor,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => BuySellTicketScreen(
                                  symbol: widget.symbol,
                                  side: OrderSide.sell,
                                ),
                              ),
                            );
                          },
                          child: const Text(
                            'SELL',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: buyColor,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => BuySellTicketScreen(
                                  symbol: widget.symbol,
                                  side: OrderSide.buy,
                                ),
                              ),
                            );
                          },
                          child: const Text(
                            'BUY',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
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

  static Widget _infoRow(
      BuildContext context,
      IconData icon,
      String label,
      String value,
      ) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        children: [
          Icon(
            icon,
            color: colors.primary,
            size: 19,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 13,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: colors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TimeButton({
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return InkWell(
      borderRadius: BorderRadius.circular(9),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: selected
              ? colors.primary
              : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected
                ? colors.onPrimary
                : colors.onSurfaceVariant,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

class CandleChartPainter extends CustomPainter {
  final int seed;
  final String timeframe;
  final Color gridColor;
  final Color upColor;
  final Color downColor;

  CandleChartPainter({
    required this.seed,
    required this.timeframe,
    required this.gridColor,
    required this.upColor,
    required this.downColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(seed);

    final count = switch (timeframe) {
      '1D' => 30,
      '1W' => 35,
      '1M' => 40,
      '3M' => 45,
      '1Y' => 50,
      _ => 30,
    };

    final movementScale = switch (timeframe) {
      '1D' => 18.0,
      '1W' => 22.0,
      '1M' => 26.0,
      '3M' => 32.0,
      '1Y' => 38.0,
      _ => 18.0,
    };

    // Chart grid
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 0.5;

    for (int i = 1; i < 4; i++) {
      final y = size.height * i / 4;

      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        gridPaint,
      );
    }

    final wickPaint = Paint()
      ..strokeWidth = 1.3;

    final bodyPaint = Paint()
      ..style = PaintingStyle.fill;

    double previous = size.height * 0.55;

    for (int i = 0; i < count; i++) {
      final movement =
          (random.nextDouble() - 0.48) * movementScale;

      final open = previous;

      final close = (open + movement)
          .clamp(10.0, size.height - 10.0)
          .toDouble();

      final high = math.max(open, close) -
          random.nextDouble() * 12;

      final low = math.min(open, close) +
          random.nextDouble() * 12;

      final x = (i + 0.5) * size.width / count;

      final color = close <= open ? upColor : downColor;

      wickPaint.color = color;
      bodyPaint.color = color;

      canvas.drawLine(
        Offset(x, high),
        Offset(x, low),
        wickPaint,
      );

      final top = math.min(open, close);
      final bottom = math.max(open, close);

      final candleHeight = math.max(
        3.0,
        bottom - top,
      );

      final candleWidth = math.min(
        6.0,
        size.width / count * 0.65,
      );

      canvas.drawRect(
        Rect.fromLTWH(
          x - candleWidth / 2,
          top,
          candleWidth,
          candleHeight,
        ),
        bodyPaint,
      );

      previous = close;
    }
  }

  @override
  bool shouldRepaint(
      covariant CandleChartPainter oldDelegate,
      ) {
    return oldDelegate.seed != seed ||
        oldDelegate.timeframe != timeframe ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.upColor != upColor ||
        oldDelegate.downColor != downColor;
  }
}
