import 'dart:async';

import 'package:flutter/material.dart';

import '../../../data/repositories/trading_repository_impl.dart';
import '../../../di/injection.dart';
import '../../../domain/entities/holding.dart';
import '../../../domain/entities/price_tick.dart';
import '../../../domain/entities/trade_order.dart';
import '../../../domain/repositories/market_repository.dart';
import '../../../domain/repositories/trading_repository.dart';

// Consistent theme with Portfolio and Orders screens.
const Color _primary = Color(0xFF36608D);
const Color _background = Color(0xFFFFFFFF);
const Color _cardBackground = Color(0xFFFFFFFF);
const Color _border = Color(0xFFDCE3EB);
const Color _muted = Color(0xFF526173);
const Color _buyBackground = Color(0xFFE7EFF6);
const Color _sell = Color(0xFFBA1A1A);
const Color _sellBackground = Color(0xFFFFDAD6);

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
  final TextEditingController quantityController = TextEditingController(
    text: '1',
  );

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
    final stock = marketRepository.getStocks().firstWhere(
      (item) => item.symbol == selectedSymbol,
      orElse: () => marketRepository.getStocks().first,
    );

    return marketRepository.currentPrices[selectedSymbol] ?? stock.pricePaise;
  }

  int get quantity => int.tryParse(quantityController.text.trim()) ?? 0;

  int get orderValuePaise => currentPricePaise * quantity;

  bool get isBuy => selectedSide == OrderSide.buy;

  String money(int paise) {
    final amount = (paise.abs() / 100).toStringAsFixed(2);
    final parts = amount.split('.');

    final grouped = parts.first.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]},',
    );

    return '₹$grouped.${parts[1]}';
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
        errorMessage = 'Insufficient balance. Available ${money(balance)}.';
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

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder:
            (dialogContext) => AlertDialog(
              backgroundColor: _cardBackground,
              title: const Text(
                'Order Successful',
                style: TextStyle(color: _primary, fontWeight: FontWeight.w600),
              ),
              content: Text(
                '${order.side.name.toUpperCase()} order executed for '
                '${order.quantity} ${order.symbol} shares at '
                '${money(order.executionPricePaise)}.',
                style: const TextStyle(color: Color(0xFF181D1A)),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  style: TextButton.styleFrom(foregroundColor: _primary),
                  child: const Text('OK'),
                ),
              ],
            ),
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } on TradingException catch (error) {
      if (!mounted) return;
      setState(() => errorMessage = error.message);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        errorMessage = 'Unable to place order. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() => isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final stocks = marketRepository.getStocks();

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: const Color(0xFF181D1A),
        elevation: 0,
        title: const Text(
          'Order Ticket',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: _border),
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
                  final holdings = holdingsSnapshot.data ?? <Holding>[];

                  final selectedHolding = holdings.where(
                    (item) => item.symbol == selectedSymbol,
                  );

                  final availableQuantity =
                      selectedHolding.isEmpty
                          ? 0
                          : selectedHolding.first.quantity;

                  final raw = quantityController.text.trim();

                  final validQuantity = RegExp(r'^[1-9]\d*$').hasMatch(raw);

                  final estimatedValue = validQuantity ? quantity * price : 0;

                  String? validation;

                  if (raw.isEmpty) {
                    validation = 'Enter a whole-number quantity.';
                  } else if (!validQuantity) {
                    validation =
                        'Quantity must be a positive whole number (no decimals or zero).';
                  } else if (isBuy && estimatedValue > balance) {
                    validation =
                        'Insufficient balance. Available ${money(balance)}.';
                  } else if (!isBuy && quantity > availableQuantity) {
                    validation =
                        'Insufficient holdings. You hold $availableQuantity shares.';
                  }

                  final loading =
                      balanceSnapshot.connectionState ==
                          ConnectionState.waiting ||
                      holdingsSnapshot.connectionState ==
                          ConnectionState.waiting;

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                    children: [
                      _stockHeader(price),

                      const SizedBox(height: 16),

                      // Instrument selector.
                      Row(
                        children: [
                          const Text(
                            'INSTRUMENT',
                            style: TextStyle(
                              color: _muted,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          DropdownButton<String>(
                            value:
                                stocks.any(
                                      (stock) => stock.symbol == selectedSymbol,
                                    )
                                    ? selectedSymbol
                                    : stocks.first.symbol,
                            dropdownColor: Colors.white,
                            underline: const SizedBox(),
                            items:
                                stocks.map((stock) {
                                  return DropdownMenuItem<String>(
                                    value: stock.symbol,
                                    child: Text(
                                      stock.symbol,
                                      style: const TextStyle(
                                        color: _primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  );
                                }).toList(),
                            onChanged:
                                isSubmitting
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
                          color: const Color(0xFFF1F5FA),
                          border: Border.all(color: _border),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _sideButton(
                                label: 'BUY',
                                side: OrderSide.buy,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: _sideButton(
                                label: 'SELL',
                                side: OrderSide.sell,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Quantity input card.
                      _card(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Quantity',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF181D1A),
                                  ),
                                ),
                                Text(
                                  isBuy
                                      ? 'Wallet: ${money(balance)}'
                                      : 'Held: $availableQuantity shares',
                                  style: const TextStyle(
                                    color: _muted,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 12),

                            TextField(
                              controller: quantityController,
                              keyboardType: TextInputType.number,
                              enabled: !isSubmitting,
                              onChanged:
                                  (_) => setState(() {
                                    errorMessage = null;
                                  }),
                              decoration: InputDecoration(
                                hintText: 'Enter whole shares',
                                filled: true,
                                fillColor: const Color(0xFFF7F9FC),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 14,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(6),
                                  borderSide: const BorderSide(color: _border),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderSide: const BorderSide(color: _border),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderSide: const BorderSide(
                                    color: _primary,
                                    width: 1.5,
                                  ),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                            ),

                            const SizedBox(height: 12),

                            Wrap(
                              spacing: 8,
                              children:
                                  [1, 5, 10, 25].map((value) {
                                    return ActionChip(
                                      label: Text('$value'),
                                      backgroundColor: _buyBackground,
                                      labelStyle: const TextStyle(
                                        color: _primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      side: BorderSide.none,
                                      onPressed:
                                          isSubmitting
                                              ? null
                                              : () => setState(() {
                                                quantityController.text =
                                                    '$value';
                                                errorMessage = null;
                                              }),
                                    );
                                  }).toList(),
                            ),

                            if (validation != null) ...[
                              const SizedBox(height: 12),
                              _errorBox(validation),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Live order summary.
                      _card(
                        child: Column(
                          children: [
                            _summaryRow('Order Type', 'Market · Instant LTP'),
                            _summaryRow('Live LTP', money(price)),
                            const Divider(height: 24, color: _border),
                            _summaryRow(
                              'Estimated Value',
                              money(estimatedValue),
                              bold: true,
                            ),
                            const SizedBox(height: 10),
                            _summaryRow(
                              'Available Balance',
                              money(balance),
                              valueColor: _primary,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Main order button.
                      SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          onPressed:
                              loading || isSubmitting || validation != null
                                  ? null
                                  : () => submitOrder(
                                    balance: balance,
                                    availableQuantity: availableQuantity,
                                  ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isBuy ? _primary : _sell,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: const Color(0xFFDCE3EB),
                            disabledForegroundColor: _muted,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          child:
                              isSubmitting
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

                      const Text(
                        'Final execution price is taken from the shared market feed when you submit.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: _muted, fontSize: 11),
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

  Widget _stockHeader(int price) {
    return _card(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  selectedSymbol,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF181D1A),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'NSE · Market Price (LTP)',
                  style: TextStyle(color: _muted, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            money(price),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sideButton({required String label, required OrderSide side}) {
    final selected = selectedSide == side;
    final buy = side == OrderSide.buy;

    return ElevatedButton(
      onPressed:
          isSubmitting
              ? null
              : () => setState(() {
                selectedSide = side;
                errorMessage = null;
              }),
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor:
            selected ? (buy ? _primary : _sell) : Colors.transparent,
        foregroundColor: selected ? Colors.white : _muted,
        disabledBackgroundColor:
            selected ? (buy ? _primary : _sell) : Colors.transparent,
        disabledForegroundColor: selected ? Colors.white : _muted,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardBackground,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: child,
    );
  }

  Widget _summaryRow(
    String label,
    String value, {
    bool bold = false,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: _muted, fontSize: 12)),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? const Color(0xFF181D1A),
              fontSize: bold ? 16 : 13,
              fontWeight: bold ? FontWeight.bold : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _errorBox(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: _sellBackground,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        message,
        style: const TextStyle(color: Color(0xFF690005), fontSize: 12),
      ),
    );
  }
}
