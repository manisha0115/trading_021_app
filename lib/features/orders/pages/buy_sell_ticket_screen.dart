
import 'dart:async';

import 'package:flutter/material.dart';

import '../../../data/repositories/trading_repository_impl.dart';
import '../../../di/injection.dart';
import '../../../domain/entities/price_tick.dart';
import '../../../domain/entities/trade_order.dart';
import '../../../domain/repositories/market_repository.dart';
import '../../../domain/repositories/trading_repository.dart';

class BuySellTicketScreen extends StatefulWidget {
  final String symbol;
  final OrderSide side;

  const BuySellTicketScreen({
    super.key,
    required this.symbol,
    required this.side,
  });

  @override
  State<BuySellTicketScreen> createState() =>
      _BuySellTicketScreenState();
}

class _BuySellTicketScreenState
    extends State<BuySellTicketScreen> {
  final quantityController = TextEditingController(text: '1');

  final tradingRepository = getIt<TradingRepository>();
  final marketRepository = getIt<MarketRepository>();

  late final Stream<PriceTick> priceStream;

  bool isSubmitting = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();

    priceStream = marketRepository.priceUpdates.where(
          (tick) => tick.symbol == widget.symbol,
    );
  }

  @override
  void dispose() {
    quantityController.dispose();
    super.dispose();
  }

  int get currentPricePaise {
    final stock = marketRepository.getStocks().firstWhere(
          (item) => item.symbol == widget.symbol,
    );

    return marketRepository.currentPrices[widget.symbol] ??
        stock.pricePaise;
  }

  int get quantity {
    return int.tryParse(quantityController.text.trim()) ?? 0;
  }

  int get orderValuePaise {
    return currentPricePaise * quantity;
  }

  String money(int paise) {
    return '₹${(paise / 100).toStringAsFixed(2)}';
  }

  Future<void> submitOrder() async {
    if (quantity <= 0) {
      setState(() {
        errorMessage = 'Enter a valid quantity greater than zero.';
      });
      return;
    }

    setState(() {
      isSubmitting = true;
      errorMessage = null;
    });

    try {
      final order = await tradingRepository.placeOrder(
        symbol: widget.symbol,
        side: widget.side,
        quantity: quantity,
      );

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Order Successful'),
            content: Text(
              '${order.side.name.toUpperCase()} order executed '
                  'for ${order.quantity} ${order.symbol} shares '
                  'at ${money(order.executionPricePaise)}.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
                child: const Text('OK'),
              ),
            ],
          );
        },
      );

      if (!mounted) return;

      // Return to the previous screen after successful execution.
      Navigator.pop(context, true);
    } on TradingException catch (error) {
      if (!mounted) return;

      setState(() {
        errorMessage = error.message;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Unable to place order. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBuy = widget.side == OrderSide.buy;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text('${isBuy ? 'Buy' : 'Sell'} ${widget.symbol}'),
        backgroundColor: Colors.white,
      ),
      body: StreamBuilder<PriceTick>(
        stream: priceStream,
        builder: (context, snapshot) {
          final price = currentPricePaise;

          return FutureBuilder<int>(
            future: tradingRepository.getWalletBalance(),
            builder: (context, balanceSnapshot) {
              final balance = balanceSnapshot.data ?? 0;

              return FutureBuilder<List<dynamic>>(
                future: Future.wait([
                  tradingRepository.getHoldings(),
                ]),
                builder: (context, holdingsSnapshot) {
                  int availableQuantity = 0;

                  if (holdingsSnapshot.hasData) {
                    final holdings =
                    holdingsSnapshot.data![0] as List;

                    for (final holding in holdings) {
                      if (holding.symbol == widget.symbol) {
                        availableQuantity = holding.quantity;
                        break;
                      }
                    }
                  }

                  return ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.symbol,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Market Price (LTP)',
                              style: TextStyle(
                                color: Colors.black54,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              money(price),
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Quantity',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: quantityController,
                              keyboardType:
                              TextInputType.number,
                              onChanged: (_) {
                                setState(() {
                                  errorMessage = null;
                                });
                              },
                              decoration: InputDecoration(
                                hintText: 'Enter quantity',
                                border: OutlineInputBorder(
                                  borderRadius:
                                  BorderRadius.circular(10),
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),

                            if (isBuy)
                              _row(
                                'Wallet Balance',
                                money(balance),
                              )
                            else
                              _row(
                                'Available Shares',
                                availableQuantity.toString(),
                              ),

                            const Divider(height: 24),

                            _row(
                              'Price per share',
                              money(price),
                            ),

                            const SizedBox(height: 10),

                            _row(
                              'Estimated Order Value',
                              quantity > 0
                                  ? money(price * quantity)
                                  : money(0),
                              bold: true,
                            ),

                            const SizedBox(height: 8),

                            const Text(
                              'Final execution price is taken from '
                                  'the shared market feed when you submit.',
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),

                      if (errorMessage != null) ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            errorMessage!,
                            style: const TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],

                      const SizedBox(height: 24),

                      SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          onPressed: isSubmitting ||
                              balanceSnapshot.connectionState ==
                                  ConnectionState.waiting ||
                              holdingsSnapshot.connectionState ==
                                  ConnectionState.waiting
                              ? null
                              : submitOrder,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isBuy
                                ? Colors.green
                                : Colors.red,
                            foregroundColor: Colors.white,
                          ),
                          child: isSubmitting
                              ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                              : Text(
                            'Confirm ${isBuy ? 'BUY' : 'SELL'}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _row(
      String label,
      String value, {
        bool bold = false,
      }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.black54),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight:
            bold ? FontWeight.bold : FontWeight.w600,
            fontSize: bold ? 16 : 14,
          ),
        ),
      ],
    );
  }
}
