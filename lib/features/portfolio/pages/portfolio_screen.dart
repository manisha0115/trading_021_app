
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../domain/entities/holding.dart';
import '../../../domain/entities/trade_order.dart';
import '../../../domain/repositories/market_repository.dart';
import '../../../domain/repositories/trading_repository.dart';
import '../../orders/pages/buy_sell_ticket_screen.dart';
import '../bloc/portfolio_bloc.dart';
import '../bloc/portfolio_event.dart';
import '../bloc/portfolio_state.dart';

final getIt = GetIt.instance;

class PortfolioScreen extends StatelessWidget {
  const PortfolioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PortfolioBloc(
        tradingRepository: getIt<TradingRepository>(),
        marketRepository: getIt<MarketRepository>(),
      )..add(const LoadPortfolioEvent()),
      child: const _PortfolioView(),
    );
  }
}

class _PortfolioView extends StatelessWidget {
  const _PortfolioView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text(
          'Portfolio',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: BlocBuilder<PortfolioBloc, PortfolioState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(state.errorMessage!),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      context.read<PortfolioBloc>().add(
                        const LoadPortfolioEvent(),
                      );
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state.holdings.isEmpty) {
            return _buildEmptyState();
          }

          return RefreshIndicator(
            onRefresh: () async {
              context.read<PortfolioBloc>().add(
                const LoadPortfolioEvent(),
              );
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildSummaryCard(state),
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'My Holdings',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    DropdownButton<PortfolioSort>(
                      value: state.sort,
                      underline: const SizedBox(),
                      items: const [
                        DropdownMenuItem(
                          value: PortfolioSort.profitLoss,
                          child: Text('P&L'),
                        ),
                        DropdownMenuItem(
                          value: PortfolioSort.symbol,
                          child: Text('Symbol'),
                        ),
                        DropdownMenuItem(
                          value: PortfolioSort.currentValue,
                          child: Text('Value'),
                        ),
                      ],
                      onChanged: (sort) {
                        if (sort != null) {
                          context.read<PortfolioBloc>().add(
                            ChangePortfolioSortEvent(sort),
                          );
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...state.sortedHoldings.map(
                      (holding) => _HoldingTile(
                    key: ValueKey(holding.symbol),
                    holding: holding,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryCard(PortfolioState state) {
    final pnl = state.totalProfitLossPaise;
    final isProfit = pnl >= 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total P&L',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 6),
          Text(
            '${isProfit ? '+' : '-'}${_money(pnl.abs())}',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: isProfit ? Colors.green : Colors.red,
            ),
          ),
          Text(
            '${isProfit ? '+' : ''}${state.totalProfitLossPercent.toStringAsFixed(2)}%',
            style: TextStyle(
              color: isProfit ? Colors.green : Colors.red,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Divider(height: 28),
          Row(
            children: [
              Expanded(
                child: _summaryItem(
                  'Invested',
                  _money(state.totalInvestedPaise),
                ),
              ),
              Expanded(
                child: _summaryItem(
                  'Current value',
                  _money(state.totalCurrentValuePaise),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.account_balance_wallet_outlined,
              size: 60,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 14),
            const Text(
              'No Holdings Yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your stocks will appear here after you complete a Buy order.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

// Custom holding tile
class _HoldingTile extends StatelessWidget {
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
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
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
                    mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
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

                // Buy More
                ListTile(
                  leading: const Icon(
                    Icons.add_circle_outline,
                    color: Colors.green,
                  ),
                  title: const Text('Buy More'),
                  onTap: () async {
                    Navigator.pop(sheetContext);

                    final result = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BuySellTicketScreen(
                          symbol: holding.symbol,
                          side: OrderSide.buy,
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

                // Exit / Sell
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

// Shared money formatter for Portfolio and HoldingTile
String _money(int paise) {
  final rupees = paise ~/ 100;
  final remainder =
  (paise % 100).abs().toString().padLeft(2, '0');

  return '₹$rupees.$remainder';
}
