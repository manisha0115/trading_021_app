
import 'dart:async';

import 'package:flutter/material.dart';

import '../../../data/repositories/trading_repository_impl.dart';
import '../../../di/injection.dart';
import '../../../domain/entities/holding.dart';
import '../../../domain/entities/price_tick.dart';
import '../../../domain/entities/trade_order.dart';
import '../../../domain/repositories/market_repository.dart';
import '../../../domain/repositories/trading_repository.dart';

class BuySellTicketScreen extends StatefulWidget {
  const BuySellTicketScreen({
    super.key,
    required this.symbol,
    required this.side,
  });

  final String symbol;
  final OrderSide side;

  @override
  State<BuySellTicketScreen> createState() => _BuySellTicketScreenState();
}

class _BuySellTicketScreenState extends State<BuySellTicketScreen> {
  final TextEditingController quantityController =
  TextEditingController(text: '1');

  final TradingRepository tradingRepository = getIt<TradingRepository>();
  final MarketRepository marketRepository = getIt<MarketRepository>();

  late final Stream<PriceTick> priceStream;
  late Future<int> walletBalanceFuture;
  late Future<List<Holding>> holdingsFuture;

  late String selectedSymbol;
  late OrderSide selectedSide;

  bool isSubmitting = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();

    selectedSymbol = widget.symbol;
    selectedSide = widget.side;

    priceStream = marketRepository.priceUpdates;

    walletBalanceFuture = tradingRepository.getWalletBalance();
    holdingsFuture = tradingRepository.getHoldings();
  }

  @override
  void dispose() {
    quantityController.dispose();
    super.dispose();
  }

  int get currentPricePaise {
    final stocks = marketRepository.getStocks();

    final stock = stocks.firstWhere(
          (item) => item.symbol == selectedSymbol,
      orElse: () => stocks.first,
    );

    return marketRepository.currentPrices[selectedSymbol] ??
        stock.pricePaise;
  }

  int get quantity =>
      int.tryParse(quantityController.text.trim()) ?? 0;

  int get orderValuePaise => currentPricePaise * quantity;

  bool get isBuy => selectedSide == OrderSide.buy;

  String money(int paise) {
    final amount = (paise.abs() / 100).toStringAsFixed(2);
    final parts = amount.split('.');

    final grouped = parts.first.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (match) => '${match[1]},',
    );

    return '${paise < 0 ? '-' : ''}₹$grouped.${parts[1]}';
  }

  void refreshAccountData() {
    setState(() {
      walletBalanceFuture = tradingRepository.getWalletBalance();
      holdingsFuture = tradingRepository.getHoldings();
    });
  }

  Future<void> submitOrder({
    required int balance,
    required int availableQuantity,
  }) async {
    if (quantity <= 0) {
      setState(() {
        errorMessage = 'Quantity must be a positive whole number.';
      });
      return;
    }

    if (isBuy && orderValuePaise > balance) {
      setState(() {
        errorMessage =
        'Insufficient balance. Available ${money(balance)}.';
      });
      return;
    }

    if (!isBuy && quantity > availableQuantity) {
      setState(() {
        errorMessage =
        'Insufficient holdings. You hold $availableQuantity shares.';
      });
      return;
    }

    setState(() {
      isSubmitting = true;
      errorMessage = null;
    });

    try {
      final order = await tradingRepository.placeOrder(
        symbol: selectedSymbol,
        side: selectedSide,
        quantity: quantity,
      );

      if (!mounted) return;

      final colors = Theme.of(context).colorScheme;

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          final dialogColors =
              Theme.of(dialogContext).colorScheme;

          return AlertDialog(
            backgroundColor: dialogColors.surface,
            icon: Icon(
              Icons.check_circle_outline,
              color: dialogColors.primary,
              size: 40,
            ),
            title: Text(
              'Order Successful',
              style: TextStyle(
                color: dialogColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            content: Text(
              '${order.side.name.toUpperCase()} order executed for '
                  '${order.quantity} ${order.symbol} shares at '
                  '${money(order.executionPricePaise)}.',
              style: TextStyle(
                color: dialogColors.onSurface,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                style: TextButton.styleFrom(
                  foregroundColor: dialogColors.primary,
                ),
                child: const Text('OK'),
              ),
            ],
          );
        },
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } on TradingException catch (error) {
      if (!mounted) return;

      setState(() {
        errorMessage = error.message;
      });
    } catch (_) {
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
    final colors = Theme.of(context).colorScheme;
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final stocks = marketRepository.getStocks();

    final buyBackground = isDark
        ? const Color(0xFF183B2D)
        : const Color(0xFFE7F5EC);

    final buyText = isDark
        ? const Color(0xFF81C995)
        : const Color(0xFF16834A);

    final sellBackground = isDark
        ? const Color(0xFF492323)
        : const Color(0xFFFFE8E6);

    final sellText = isDark
        ? const Color(0xFFFF9B91)
        : const Color(0xFFBA1A1A);

    final buyColor = colors.primary;
    final sellColor = sellText;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          'Order Ticket',
          style: TextStyle(
            color: colors.onSurface,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            thickness: 1,
            color: colors.outlineVariant,
          ),
        ),
      ),
      body: StreamBuilder<PriceTick>(
        stream: priceStream,
        builder: (context, priceSnapshot) {
          final price = currentPricePaise;

          return FutureBuilder<int>(
            future: walletBalanceFuture,
            builder: (context, balanceSnapshot) {
              final balance = balanceSnapshot.data ?? 0;

              return FutureBuilder<List<Holding>>(
                future: holdingsFuture,
                builder: (context, holdingsSnapshot) {
                  final holdings =
                      holdingsSnapshot.data ?? <Holding>[];

                  final selectedHolding = holdings.where(
                        (item) => item.symbol == selectedSymbol,
                  );

                  final availableQuantity =
                  selectedHolding.isEmpty
                      ? 0
                      : selectedHolding.first.quantity;

                  final raw = quantityController.text.trim();

                  final validQuantity =
                  RegExp(r'^[1-9]\d*$').hasMatch(raw);

                  final estimatedValue =
                  validQuantity ? quantity * price : 0;

                  String? validation;

                  if (raw.isEmpty) {
                    validation = 'Enter a whole-number quantity.';
                  } else if (!validQuantity) {
                    validation =
                    'Quantity must be a positive whole number (no decimals or zero).';
                  } else if (isBuy && estimatedValue > balance) {
                    validation =
                    'Insufficient balance. Available ${money(balance)}.';
                  } else if (!isBuy &&
                      quantity > availableQuantity) {
                    validation =
                    'Insufficient holdings. You hold $availableQuantity shares.';
                  }

                  final loading =
                      balanceSnapshot.connectionState ==
                          ConnectionState.waiting ||
                          holdingsSnapshot.connectionState ==
                              ConnectionState.waiting;

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(
                        16, 16, 16, 28),
                    children: [
                      _stockHeader(
                        context,
                        price,
                      ),

                      const SizedBox(height: 16),

                      // Instrument selector.
                      Row(
                        children: [
                          Text(
                            'INSTRUMENT',
                            style: TextStyle(
                              color: colors.onSurfaceVariant,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          DropdownButton<String>(
                            value: stocks.any(
                                  (stock) =>
                              stock.symbol == selectedSymbol,
                            )
                                ? selectedSymbol
                                : stocks.first.symbol,
                            dropdownColor: colors.surfaceContainer,
                            style: TextStyle(
                              color: colors.onSurface,
                            ),
                            underline: const SizedBox(),
                            items: stocks.map((stock) {
                              return DropdownMenuItem<String>(
                                value: stock.symbol,
                                child: Text(
                                  stock.symbol,
                                  style: TextStyle(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: isSubmitting
                                ? null
                                : (value) {
                              if (value == null) return;

                              setState(() {
                                selectedSymbol = value;
                                errorMessage = null;
                                quantityController.text = '1';
                              });
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // BUY / SELL toggle.
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerHighest,
                          border: Border.all(
                            color: colors.outlineVariant,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _sideButton(
                                context,
                                label: 'BUY',
                                side: OrderSide.buy,
                                selectedColor: buyColor,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: _sideButton(
                                context,
                                label: 'SELL',
                                side: OrderSide.sell,
                                selectedColor: sellColor,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Quantity input card.
                      _card(
                        context,
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Quantity',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: colors.onSurface,
                                  ),
                                ),
                                Text(
                                  isBuy
                                      ? 'Wallet: ${money(balance)}'
                                      : 'Held: $availableQuantity shares',
                                  style: TextStyle(
                                    color: colors.onSurfaceVariant,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 12),

                            TextField(
                              controller: quantityController,
                              keyboardType:
                              TextInputType.number,
                              enabled: !isSubmitting,
                              style: TextStyle(
                                color: colors.onSurface,
                              ),
                              onChanged: (_) {
                                setState(() {
                                  errorMessage = null;
                                });
                              },
                              decoration: InputDecoration(
                                hintText: 'Enter whole shares',
                                hintStyle: TextStyle(
                                  color: colors.onSurfaceVariant,
                                ),
                                filled: true,
                                fillColor:
                                colors.surfaceContainerHighest,
                                contentPadding:
                                const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 14,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius:
                                  BorderRadius.circular(6),
                                  borderSide: BorderSide(
                                    color: colors.outlineVariant,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                    color: colors.outlineVariant,
                                  ),
                                  borderRadius:
                                  BorderRadius.circular(6),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                    color: colors.primary,
                                    width: 1.5,
                                  ),
                                  borderRadius:
                                  BorderRadius.circular(6),
                                ),
                              ),
                            ),

                            const SizedBox(height: 12),

                            Wrap(
                              spacing: 8,
                              children: [1, 5, 10, 25].map((value) {
                                return ActionChip(
                                  label: Text('$value'),
                                  backgroundColor: buyBackground,
                                  labelStyle: TextStyle(
                                    color: buyText,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  side: BorderSide.none,
                                  onPressed: isSubmitting
                                      ? null
                                      : () {
                                    setState(() {
                                      quantityController.text =
                                      '$value';
                                      errorMessage = null;
                                    });
                                  },
                                );
                              }).toList(),
                            ),

                            if (validation != null ||
                                errorMessage != null) ...[
                              const SizedBox(height: 12),
                              _errorBox(
                                context,
                                errorMessage ?? validation!,
                                background: sellBackground,
                                foreground: sellText,
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Live order summary.
                      _card(
                        context,
                        child: Column(
                          children: [
                            _summaryRow(
                              context,
                              'Order Type',
                              'Market · Instant LTP',
                            ),
                            _summaryRow(
                              context,
                              'Live LTP',
                              money(price),
                            ),
                            Divider(
                              height: 24,
                              color: colors.outlineVariant,
                            ),
                            _summaryRow(
                              context,
                              'Estimated Value',
                              money(estimatedValue),
                              bold: true,
                            ),
                            const SizedBox(height: 10),
                            _summaryRow(
                              context,
                              'Available Balance',
                              money(balance),
                              valueColor: colors.primary,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Main order button.
                      SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          onPressed: loading ||
                              isSubmitting ||
                              validation != null
                              ? null
                              : () => submitOrder(
                            balance: balance,
                            availableQuantity:
                            availableQuantity,
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                            isBuy ? buyColor : sellColor,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor:
                            colors.surfaceContainerHighest,
                            disabledForegroundColor:
                            colors.onSurfaceVariant,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius.circular(6),
                            ),
                          ),
                          child: isSubmitting
                              ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                              : Text(
                            '${isBuy ? 'Buy' : 'Sell'} $selectedSymbol · ${money(estimatedValue)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        'Final execution price is taken from the shared simulated market feed when you submit.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 11,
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

  Widget _stockHeader(BuildContext context, int price) {
    final colors = Theme.of(context).colorScheme;

    return _card(
      context,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  selectedSymbol,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'SIMULATED · Market Price (LTP)',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            money(price),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: colors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sideButton(
      BuildContext context, {
        required String label,
        required OrderSide side,
        required Color selectedColor,
      }) {
    final colors = Theme.of(context).colorScheme;
    final selected = selectedSide == side;

    return ElevatedButton(
      onPressed: isSubmitting
          ? null
          : () {
        setState(() {
          selectedSide = side;
          errorMessage = null;
        });
      },
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor:
        selected ? selectedColor : Colors.transparent,
        foregroundColor:
        selected ? Colors.white : colors.onSurfaceVariant,
        disabledBackgroundColor:
        selected ? selectedColor : Colors.transparent,
        disabledForegroundColor:
        selected ? Colors.white : colors.onSurfaceVariant,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _card(
      BuildContext context, {
        required Widget child,
      }) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(
          color: colors.outlineVariant,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: child,
    );
  }

  Widget _summaryRow(
      BuildContext context,
      String label,
      String value, {
        bool bold = false,
        Color? valueColor,
      }) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? colors.onSurface,
              fontSize: bold ? 16 : 13,
              fontWeight:
              bold ? FontWeight.bold : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _errorBox(
      BuildContext context,
      String message, {
        required Color background,
        required Color foreground,
      }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        message,
        style: TextStyle(
          color: foreground,
          fontSize: 12,
        ),
      ),
    );
  }
}
