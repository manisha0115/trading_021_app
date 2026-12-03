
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
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final primaryColor = isDark
        ? const Color(0xFF4A90D9)
        : const Color(0xFF36608D);

    final gainColor = isDark
        ? const Color(0xFF69A9E8)
        : const Color(0xFF36608D);

    final gainContainer = isDark
        ? const Color(0xFF193653)
        : const Color(0xFFE7EFF6);

    final lossColor = isDark
        ? const Color(0xFFFF8585)
        : const Color(0xFFBA1A1A);

    final lossContainer = isDark
        ? const Color(0xFF542B30)
        : const Color(0xFFFFDAD6);

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        toolbarHeight: 76,
        elevation: 0,
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              height: 34,
              width: 34,
              decoration: BoxDecoration(
                color: primaryColor,
                borderRadius: BorderRadius.circular(6),
              ),
              alignment: Alignment.center,
              child: const Text(
                '021',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Holdings',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: colors.onSurface,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: gainContainer,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.bolt,
                    size: 15,
                    color: gainColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Mock Live',
                    style: TextStyle(
                      color: gainColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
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
      body: BlocBuilder<PortfolioBloc, PortfolioState>(
        builder: (context, state) {
          if (state.isLoading) {
            return Center(
              child: CircularProgressIndicator(
                color: primaryColor,
              ),
            );
          }

          if (state.errorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 42,
                      color: lossColor,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      state.errorMessage!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 16),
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
              ),
            );
          }

          if (state.holdings.isEmpty) {
            return _buildEmptyState(context);
          }

          return RefreshIndicator(
            color: primaryColor,
            onRefresh: () async {
              context.read<PortfolioBloc>().add(
                const LoadPortfolioEvent(),
              );
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                16,
                18,
                16,
                28,
              ),
              children: [
                _buildSummaryCard(context, state),
                const SizedBox(height: 24),

                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'HOLDINGS (${state.holdings.length})',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ),
                    _sortButton(
                      context,
                      state,
                      PortfolioSort.profitLoss,
                      'P&L',
                    ),
                    const SizedBox(width: 5),
                    _sortButton(
                      context,
                      state,
                      PortfolioSort.symbol,
                      'Symbol',
                    ),
                    const SizedBox(width: 5),
                    _sortButton(
                      context,
                      state,
                      PortfolioSort.currentValue,
                      'Value',
                    ),
                  ],
                ),
                const SizedBox(height: 14),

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

  Widget _sortButton(
      BuildContext context,
      PortfolioState state,
      PortfolioSort sort,
      String label,
      ) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSelected = state.sort == sort;

    final primaryColor = isDark
        ? const Color(0xFF4A90D9)
        : const Color(0xFF36608D);

    return InkWell(
      borderRadius: BorderRadius.circular(30),
      onTap: () {
        context.read<PortfolioBloc>().add(
          ChangePortfolioSortEvent(sort),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 11,
          vertical: 7,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? primaryColor
              : colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(30),
          border: isSelected
              ? null
              : Border.all(
            color: colors.outlineVariant,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: isSelected
                ? Colors.white
                : colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(
      BuildContext context,
      PortfolioState state,
      ) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final gainColor = isDark
        ? const Color(0xFF69A9E8)
        : const Color(0xFF36608D);

    final gainContainer = isDark
        ? const Color(0xFF193653)
        : const Color(0xFFE7EFF6);

    final lossColor = isDark
        ? const Color(0xFFFF8585)
        : const Color(0xFFBA1A1A);

    final lossContainer = isDark
        ? const Color(0xFF542B30)
        : const Color(0xFFFFDAD6);

    final pnl = state.totalProfitLossPaise;
    final isProfit = pnl >= 0;
    final pnlColor = isProfit ? gainColor : lossColor;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: colors.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TOTAL P&L',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.7,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      '${isProfit ? '+' : '-'}${_money(pnl.abs())}',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: pnlColor,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: isProfit
                      ? gainContainer
                      : lossContainer,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  '${isProfit ? '+' : ''}${state.totalProfitLossPercent.toStringAsFixed(2)}%',
                  style: TextStyle(
                    color: isProfit ? gainColor : lossColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 17),
            child: Divider(
              height: 1,
              color: colors.outlineVariant,
            ),
          ),
          Row(
            children: [
              Expanded(
                child: _summaryItem(
                  context,
                  'Invested',
                  _money(state.totalInvestedPaise),
                ),
              ),
              Expanded(
                child: _summaryItem(
                  context,
                  'Current Value',
                  _money(state.totalCurrentValuePaise),
                  alignEnd: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryItem(
      BuildContext context,
      String label,
      String value, {
        bool alignEnd = false,
      }) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            color: colors.onSurface,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final primaryColor = isDark
        ? const Color(0xFF4A90D9)
        : const Color(0xFF36608D);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 35,
          ),
          decoration: BoxDecoration(
            color: colors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: colors.outlineVariant,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 54,
                width: 54,
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.account_balance_wallet_outlined,
                  color: primaryColor,
                  size: 28,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'No active holdings',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Place a Buy order from Watchlist or Live Prices to build your portfolio.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HoldingTile extends StatelessWidget {
  final Holding holding;

  const _HoldingTile({
    super.key,
    required this.holding,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final gainColor = isDark
        ? const Color(0xFF69A9E8)
        : const Color(0xFF36608D);

    final lossColor = isDark
        ? const Color(0xFFFF8585)
        : const Color(0xFFBA1A1A);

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
        final pnlColor = isProfit ? gainColor : lossColor;

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: colors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: colors.outlineVariant,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => _showHoldingOptions(context),
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Flexible(
                              child: Text(
                                holding.symbol,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: colors.onSurface,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: colors.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Text(
                                '${holding.quantity} qty',
                                style: TextStyle(
                                  color: colors.onSurfaceVariant,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          '${isProfit ? '+' : '-'}${_money(pnl.abs())}',
                          textAlign: TextAlign.end,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: pnlColor,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 13),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Avg ${_money(holding.averagePricePaise)}',
                          style: TextStyle(
                            color: colors.onSurfaceVariant,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'LTP ${_money(ltpPaise)}',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: colors.onSurfaceVariant,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'Val ${_money(currentValue)}',
                          textAlign: TextAlign.end,
                          style: TextStyle(
                            color: colors.onSurface,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      Icon(
                        isProfit
                            ? Icons.trending_up
                            : Icons.trending_down,
                        size: 14,
                        color: pnlColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${isProfit ? '+' : ''}${pnlPercent.toStringAsFixed(2)}%',
                        style: TextStyle(
                          color: pnlColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Tap for options',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(width: 3),
                      Icon(
                        Icons.chevron_right,
                        size: 15,
                        color: colors.onSurfaceVariant,
                      ),
                    ],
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
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final gainColor = isDark
        ? const Color(0xFF69A9E8)
        : const Color(0xFF36608D);

    final lossColor = isDark
        ? const Color(0xFFFF8585)
        : const Color(0xFFBA1A1A);

    showModalBottomSheet(
      context: context,
      backgroundColor: colors.surface,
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
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${holding.quantity} shares available',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                ListTile(
                  leading: Icon(
                    Icons.add_circle_outline,
                    color: gainColor,
                  ),
                  title: Text(
                    'Buy More',
                    style: TextStyle(
                      color: colors.onSurface,
                    ),
                  ),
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
                ListTile(
                  leading: Icon(
                    Icons.exit_to_app,
                    color: lossColor,
                  ),
                  title: Text(
                    'Exit',
                    style: TextStyle(
                      color: lossColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    'Sell your shares',
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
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
}

String _money(int paise) {
  final rupees = paise ~/ 100;
  final remainder = (paise % 100).abs().toString().padLeft(2, '0');

  return '₹$rupees.$remainder';
}
