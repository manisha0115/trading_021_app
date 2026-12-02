import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../domain/entities/trade_order.dart';
import '../../../domain/repositories/trading_repository.dart';
import '../bloc/orders_bloc.dart';
import '../bloc/orders_event.dart';
import '../bloc/orders_state.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OrdersBloc(
        tradingRepository: GetIt.instance<TradingRepository>(),
      )..add(const LoadOrdersEvent()),
      child: const _OrdersView(),
    );
  }
}

class _OrdersView extends StatelessWidget {
  const _OrdersView();

  static const Color _background = Color(0xFFFFFFFF);
  static const Color _primary = Color(0xFF36608D);
  static const Color _text = Color(0xFF181D1A);
  static const Color _muted = Color(0xFF526173);
  static const Color _border = Color(0xFFDCE3EB);
  static const Color _card = Color(0xFFFFFFFF);

  static const Color _buyBackground = Color(0xFFE7EFF6);
  static const Color _buyText = Color(0xFF36608D);

  static const Color _sellBackground = Color(0xFFFFDAD6);
  static const Color _sellText = Color(0xFFBA1A1A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: _text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text(
          'Order History',
          style: TextStyle(
            color: _text,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: _border),
        ),
      ),
      body: BlocBuilder<OrdersBloc, OrdersState>(
        builder: (context, state) {
          if (state.isLoading && state.orders.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: _primary),
            );
          }

          if (state.errorMessage != null && state.orders.isEmpty) {
            return _ErrorView(
              message: state.errorMessage!,
              onRetry: () => context
                  .read<OrdersBloc>()
                  .add(const LoadOrdersEvent()),
            );
          }

          return RefreshIndicator(
            color: _primary,
            onRefresh: () async {
              context.read<OrdersBloc>().add(const LoadOrdersEvent());
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate(
                      [
                        Row(
                          children: [
                            _FilterChip(
                              label: 'All',
                              selected: state.filter == OrdersFilter.all,
                              onTap: () => _changeFilter(
                                context,
                                OrdersFilter.all,
                              ),
                            ),
                            const SizedBox(width: 8),
                            _FilterChip(
                              label: 'Buy',
                              selected: state.filter == OrdersFilter.buy,
                              onTap: () => _changeFilter(
                                context,
                                OrdersFilter.buy,
                              ),
                            ),
                            const SizedBox(width: 8),
                            _FilterChip(
                              label: 'Sell',
                              selected: state.filter == OrdersFilter.sell,
                              onTap: () => _changeFilter(
                                context,
                                OrdersFilter.sell,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF0F5F0),
                                border: Border.all(color: _border),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${state.orders.length} Orders',
                                style: const TextStyle(
                                  color: _muted,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (state.filteredOrders.isEmpty)
                          const _EmptyOrdersView()
                        else
                          ...state.filteredOrders.map(
                                (order) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _OrderHistoryCard(order: order),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _changeFilter(BuildContext context, OrdersFilter filter) {
    context.read<OrdersBloc>().add(ChangeOrdersFilterEvent(filter));
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? _OrdersView._primary : const Color(0xFFF0F5F0),
      borderRadius: BorderRadius.circular(30),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            border: selected ? null : Border.all(color: _OrdersView._border),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : _OrdersView._muted,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _OrderHistoryCard extends StatelessWidget {
  const _OrderHistoryCard({required this.order});

  final TradeOrder order;

  @override
  Widget build(BuildContext context) {
    final isBuy = order.side == OrderSide.buy;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _OrdersView._card,
        border: Border.all(color: _OrdersView._border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: isBuy
                      ? _OrdersView._buyBackground
                      : _OrdersView._sellBackground,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  isBuy ? 'BUY' : 'SELL',
                  style: TextStyle(
                    color: isBuy
                        ? _OrdersView._buyText
                        : _OrdersView._sellText,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  order.symbol,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _OrdersView._text,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _money(order.orderValuePaise),
                style: const TextStyle(
                  color: _OrdersView._text,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${order.quantity} shares @ ${_money(order.executionPricePaise)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _OrdersView._muted,
                    fontSize: 11,
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _formatDate(order.createdAt),
                textAlign: TextAlign.end,
                style: const TextStyle(
                  color: _OrdersView._muted,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Icon(
                Icons.receipt_long_outlined,
                size: 13,
                color: _OrdersView._muted.withValues(alpha: 0.8),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  'ID: ${order.id}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _OrdersView._muted,
                    fontSize: 10,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
              Text(
                _statusLabel(order.status),
                style: TextStyle(
                  color: order.status == OrderStatus.executed
                      ? const Color(0xFF047857)
                      : const Color(0xFFBA1A1A),
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _statusLabel(OrderStatus status) {
    switch (status) {
      case OrderStatus.executed:
        return 'Executed';
      case OrderStatus.rejected:
        return 'Rejected';
    }
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    final now = DateTime.now();
    final isToday = local.year == now.year &&
        local.month == now.month &&
        local.day == now.day;
    final yesterday = now.subtract(const Duration(days: 1));
    final isYesterday = local.year == yesterday.year &&
        local.month == yesterday.month &&
        local.day == yesterday.day;

    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    final time = '$hour:$minute IST';

    if (isToday) return 'Today · $time';
    if (isYesterday) return 'Yesterday · $time';

    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final year = local.year;
    return '$day/$month/$year · $time';
  }
}

class _EmptyOrdersView extends StatelessWidget {
  const _EmptyOrdersView();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 72),
      child: Column(
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 54,
            color: _OrdersView._muted.withValues(alpha: 0.65),
          ),
          const SizedBox(height: 14),
          const Text(
            'No Orders Found',
            style: TextStyle(
              color: _OrdersView._text,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Your Buy and Sell orders will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _OrdersView._muted,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: _OrdersView._muted),
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: _OrdersView._primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

String _money(int paise) {
  final rupees = paise ~/ 100;
  final remainder = (paise % 100).abs().toString().padLeft(2, '0');
  return '₹$rupees.$remainder';
}
