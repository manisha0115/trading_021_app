

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/holding.dart';
import '../../../domain/entities/trade_order.dart';
import '../bloc/portfolio_bloc.dart';
import '../bloc/portfolio_event.dart';
import '../bloc/portfolio_state.dart';
import '../../orders/pages/buy_sell_ticket_screen.dart';class _HoldingTile extends StatelessWidget {

  final Holding holding;

  const _HoldingTile({
    super.key,
    required this.holding,
  });

  @override
  Widget build(BuildContext context) {
    return BlocSelector<PortfolioBloc, PortfolioState, int>(
      selector: (state) => state.priceFor(
        holding.symbol,
        holding.averagePricePaise,
      ),
      builder: (context, ltpPaise) {
        final invested = holding.investedValuePaise;
        final currentValue = holding.quantity * ltpPaise;
        final pnl = currentValue - invested;

        final pnlPercent =
        invested == 0 ? 0.0 : (pnl / invested) * 100;

        final isProfit = pnl >= 0;

        return Card(
          color: Colors.white,
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _showHoldingOptions(context),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              holding.symbol,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              '${holding.quantity} shares · Avg. ${_money(holding.averagePricePaise)}',
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            _money(currentValue),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${isProfit ? '+' : '-'}${_money(pnl.abs())} (${pnlPercent.toStringAsFixed(2)}%)',
                            style: TextStyle(
                              color: isProfit
                                  ? Colors.green
                                  : Colors.red,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const Divider(height: 22),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _detail('LTP', _money(ltpPaise)),
                      _detail('Invested', _money(invested)),
                      _detail(
                        'P&L',
                        '${isProfit ? '+' : '-'}${_money(pnl.abs())}',
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  const Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'Tap for Buy / Exit options',
                      style: TextStyle(
                        color: Colors.blueGrey,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
  String _money(int paise) {
    final rupees = paise ~/ 100;
    final remainder = (paise % 100).abs().toString().padLeft(2, '0');

    return '₹$rupees.$remainder';
  }
  // Buy More / Exit bottom sheet
  void _showHoldingOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  holding.symbol,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  '${holding.quantity} shares available',
                  style: const TextStyle(color: Colors.grey),
                ),

                const SizedBox(height: 20),

                ListTile(
                  leading: const Icon(
                    Icons.add_circle_outline,
                    color: Colors.green,
                  ),
                  title: const Text('Buy More'),
                  onTap: () {
                    Navigator.pop(sheetContext);

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BuySellTicketScreen(
                          symbol: holding.symbol,
                          side: OrderSide.buy,
                        ),
                      ),
                    ).then((result) {
                      if (!context.mounted) return;

                      if (result == true) {
                        context.read<PortfolioBloc>().add(
                          const LoadPortfolioEvent(),
                        );
                      }
                    });
                  },
                ),

                ListTile(
                  leading: const Icon(
                    Icons.exit_to_app,
                    color: Colors.red,
                  ),
                  title: const Text(
                    'Exit',
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: const Text('Sell your shares'),
                  onTap: () async {
                    Navigator.pop(sheetContext);

                    final result = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BuySellTicketScreen(
                          symbol: holding.symbol,
                          side: OrderSide.sell,
                        ),
                      ),
                    );

                    if (!context.mounted) return;

                    if (result == true) {
                      context.read<PortfolioBloc>().add(
                        const LoadPortfolioEvent(),
                      );
                    }
                  },
                ),

                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }

  // Small holding details
  Widget _detail(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
