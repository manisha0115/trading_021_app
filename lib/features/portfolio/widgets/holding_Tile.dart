import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/holding.dart';
import '../../../domain/entities/trade_order.dart';
import '../bloc/portfolio_bloc.dart';
import '../bloc/portfolio_event.dart';
import '../bloc/portfolio_state.dart';
import '../../orders/pages/buy_sell_ticket_screen.dart';

enum _HoldingSort { pnl, symbol, value }

class HoldingsScreen extends StatefulWidget {
  /// Pass the holdings already loaded by PortfolioBloc.
  const HoldingsScreen({super.key, required this.holdings});

  final List<Holding> holdings;

  @override
  State<HoldingsScreen> createState() => _HoldingsScreenState();
}

class _HoldingsScreenState extends State<HoldingsScreen> {
  _HoldingSort _sort = _HoldingSort.pnl;

  String _money(int paise) {
    final value = (paise.abs() / 100).toStringAsFixed(2);
    final parts = value.split('.');
    final digits = parts.first;
    final grouped = digits.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (match) => '${match[1]},',
    );
    return '₹$grouped.${parts[1]}';
  }

  String _signedMoney(int paise) =>
      '${paise >= 0 ? '+' : '-'}${_money(paise)}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6FBF5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6FBF5),
        foregroundColor: const Color(0xFF181D1A),
        elevation: 0,
        title: const Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: Color(0xFF005D42),
              child: Text(
                '021',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
            SizedBox(width: 10),
            Text(
              'Holdings',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: const Color(0xFFBDFFDF),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              '● NSE Live',
              style: TextStyle(
                color: Color(0xFF003827),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: BlocBuilder<PortfolioBloc, PortfolioState>(
        builder: (context, state) => _buildBody(context, state),
      ),
      bottomNavigationBar: _bottomNavigation(),
    );
  }

  Widget _buildBody(BuildContext context, PortfolioState state) {
    final rows = widget.holdings.map((holding) {
      return _HoldingData(
        holding: holding,
        invested: holding.investedValuePaise,
        current: holding.quantity *
            state.priceFor(holding.symbol, holding.averagePricePaise),
      );
    }).toList();

    rows.sort((a, b) {
      switch (_sort) {
        case _HoldingSort.pnl:
          return b.pnl.compareTo(a.pnl);
        case _HoldingSort.symbol:
          return a.holding.symbol.compareTo(b.holding.symbol);
        case _HoldingSort.value:
          return b.current.compareTo(a.current);
      }
    });

    final invested = rows.fold<int>(0, (sum, row) => sum + row.invested);
    final current = rows.fold<int>(0, (sum, row) => sum + row.current);
    final pnl = current - invested;
    final pnlPercent = invested == 0 ? 0.0 : pnl / invested * 100;
    final isGain = pnl >= 0;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: const Color(0xFFBDC9C1)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TOTAL P&L',
                        style: TextStyle(
                          color: Color(0xFF3E4943),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        _signedMoney(pnl),
                        style: TextStyle(
                          color: isGain
                              ? const Color(0xFF047857)
                              : const Color(0xFFBA1A1A),
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: isGain
                          ? const Color(0xFFBDFFDF)
                          : const Color(0xFFFFDAD6),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${pnl >= 0 ? '+' : ''}${pnlPercent.toStringAsFixed(2)}%',
                      style: TextStyle(
                        color: isGain
                            ? const Color(0xFF003827)
                            : const Color(0xFF690005),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _summaryValue('Invested', _money(invested)),
                  _summaryValue('Current Value', _money(current),
                      alignEnd: true),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: Text(
                'HOLDINGS (${rows.length})',
                style: const TextStyle(
                  color: Color(0xFF3E4943),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            _sortChip('P&L', _HoldingSort.pnl),
            const SizedBox(width: 5),
            _sortChip('Symbol', _HoldingSort.symbol),
            const SizedBox(width: 5),
            _sortChip('Value', _HoldingSort.value),
          ],
        ),
        const SizedBox(height: 12),
        if (rows.isEmpty)
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFBDC9C1)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Column(
              children: [
                Icon(Icons.account_balance_wallet_outlined,
                    size: 42, color: Color(0xFF005D42)),
                SizedBox(height: 12),
                Text('No active holdings',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 5),
                Text(
                  'Place a Buy order to build your portfolio.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF3E4943), fontSize: 12),
                ),
              ],
            ),
          )
        else
          ...rows.map((row) => _holdingCard(context, row)),
      ],
    );
  }

  Widget _summaryValue(String label, String value, {bool alignEnd = false}) {
    return Column(
      crossAxisAlignment:
      alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                color: Color(0xFF3E4943), fontSize: 12)),
        const SizedBox(height: 5),
        Text(value,
            style: const TextStyle(
                fontWeight: FontWeight.w600, fontSize: 15)),
      ],
    );
  }

  Widget _sortChip(String label, _HoldingSort value) {
    final selected = _sort == value;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => setState(() => _sort = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFF005D42)
              : const Color(0xFFF0F5F0),
          border: Border.all(
            color: selected
                ? const Color(0xFF005D42)
                : const Color(0xFFBDC9C1),
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : const Color(0xFF3E4943),
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _holdingCard(BuildContext context, _HoldingData row) {
    final gain = row.pnl >= 0;
    final ltp = row.holding.quantity == 0
        ? row.holding.averagePricePaise
        : row.current ~/ row.holding.quantity;
    final pct = row.invested == 0 ? 0.0 : row.pnl / row.invested * 100;

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => _showHoldingOptions(context, row.holding),
      child: Container(
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFBDC9C1)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          row.holding.symbol,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 16),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _smallBadge('${row.holding.quantity} qty'),
                    ],
                  ),
                ),
                Text(
                  '${_signedMoney(row.pnl)} (${pct >= 0 ? '+' : ''}${pct.toStringAsFixed(2)}%)',
                  style: TextStyle(
                    color: gain
                        ? const Color(0xFF047857)
                        : const Color(0xFFBA1A1A),
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    'Avg ${_money(row.holding.averagePricePaise)} · LTP ${_money(ltp)}',
                    style: const TextStyle(
                        color: Color(0xFF3E4943), fontSize: 11),
                  ),
                ),
                Text(
                  'Val ${_money(row.current)}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 11),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Tap for Buy / Exit options',
                style: TextStyle(
                    color: Color(0xFF60716A), fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _smallBadge(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: const Color(0xFFF0F5F0),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(text,
        style: const TextStyle(
            color: Color(0xFF3E4943), fontSize: 10)),
  );

  void _showHoldingOptions(BuildContext context, Holding holding) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(holding.symbol,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              Text('${holding.quantity} shares available',
                  style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 18),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.add_circle_outline,
                    color: Color(0xFF047857)),
                title: const Text('Buy More'),
                onTap: () => _openTicket(
                  context,
                  sheetContext,
                  holding.symbol,
                  OrderSide.buy,
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.exit_to_app, color: Colors.red),
                title: const Text('Exit',
                    style: TextStyle(
                        color: Colors.red, fontWeight: FontWeight.w600)),
                subtitle: const Text('Sell your shares'),
                onTap: () => _openTicket(
                  context,
                  sheetContext,
                  holding.symbol,
                  OrderSide.sell,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openTicket(
      BuildContext pageContext,
      BuildContext sheetContext,
      String symbol,
      OrderSide side,
      ) async {
    Navigator.pop(sheetContext);
    final result = await Navigator.push<bool>(
      pageContext,
      MaterialPageRoute(
        builder: (_) => BuySellTicketScreen(symbol: symbol, side: side),
      ),
    );
    if (!pageContext.mounted) return;
    if (result == true) {
      pageContext.read<PortfolioBloc>().add(const LoadPortfolioEvent());
    }
  }

  Widget _bottomNavigation() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFBDC9C1))),
      ),
      child: const SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _BottomItem(icon: Icons.bookmark_border, label: 'Watchlist'),
            _BottomItem(icon: Icons.monitor_heart_outlined, label: 'Market'),
            _BottomItem(
              icon: Icons.account_balance_wallet,
              label: 'Holdings',
              selected: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomItem extends StatelessWidget {
  const _BottomItem({
    required this.icon,
    required this.label,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final color =
    selected ? const Color(0xFF005D42) : const Color(0xFF60716A);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 3),
          Text(label,
              style: TextStyle(
                  color: color, fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _HoldingData {
  const _HoldingData({
    required this.holding,
    required this.invested,
    required this.current,
  });

  final Holding holding;
  final int invested;
  final int current;

  int get pnl => current - invested;
}
