import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../di/injection.dart';
import '../../../core/utils/money.dart';
import '../../../domain/entities/stock.dart';
import '../../../domain/entities/trade_order.dart';
import '../../../domain/repositories/market_repository.dart';
import '../../../domain/repositories/watchlist_repository.dart';
import '../../orders/pages/buy_sell_ticket_screen.dart';
import '../../shared/widgets/live_quote_builder.dart';
import '../bloc/watchlist_bloc.dart';
import '../bloc/watchlist_event.dart';
import '../bloc/watchlist_state.dart';

class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => WatchlistBloc(
        watchlistRepository: getIt<WatchlistRepository>(),
        marketRepository: getIt<MarketRepository>(),
      )..add(LoadWatchlistsEvent()),
      child: const WatchlistView(),
    );
  }
}

class WatchlistView extends StatelessWidget {
  const WatchlistView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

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
            const Text(
              'Watchlist',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              children: [
                Icon(Icons.bolt, size: 14, color: colors.onPrimaryContainer),
                const SizedBox(width: 4),
                Text(
                  'NSE',
                  style: TextStyle(
                    color: colors.onPrimaryContainer,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Create watchlist',
            onPressed: () => _showCreateDialog(context),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: BlocBuilder<WatchlistBloc, WatchlistState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.errorMessage != null) {
            return Center(child: Text(state.errorMessage!));
          }

          final selected = state.selectedWatchlist;
          final stocks = state.watchlistStocks;

          if (selected == null) {
            return const Center(child: Text('No watchlist available'));
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Watchlist selector strip
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                decoration: BoxDecoration(
                  color: colors.surface,
                  border: Border(
                    bottom: BorderSide(color: colors.outlineVariant),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildWatchlistSelector(context, state),
                    ),
                    const SizedBox(width: 8),
                    _smallActionButton(
                      context,
                      icon: Icons.edit_outlined,
                      tooltip: 'Rename watchlist',
                      onPressed: () => _showRenameDialog(context, state),
                    ),
                    const SizedBox(width: 5),
                    _smallActionButton(
                      context,
                      icon: Icons.delete_outline,
                      tooltip: 'Delete watchlist',
                      color: colors.error,
                      onPressed: state.watchlists.length <= 1
                          ? null
                          : () {
                        final current = state.selectedWatchlist;
                        if (current != null) {
                          context.read<WatchlistBloc>().add(
                            DeleteWatchlistEvent(id: current.id),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            selected.name,
                            style: TextStyle(
                              color: colors.onSurface,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Track your selected NSE stocks',
                            style: TextStyle(
                              color: colors.onSurfaceVariant,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Text(
                        '${stocks.length} / 10',
                        style: TextStyle(
                          color: colors.onSurface,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: stocks.isEmpty
                    ? _buildEmptyState(context)
                    : ReorderableListView.builder(
                  buildDefaultDragHandles: false,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  itemCount: stocks.length,
                  onReorder: (oldIndex, newIndex) {
                    context.read<WatchlistBloc>().add(
                      ReorderWatchlistStocksEvent(
                        oldIndex: oldIndex,
                        newIndex: newIndex,
                      ),
                    );
                  },
                  itemBuilder: (context, index) {
                    final stock = stocks[index];
                    return _buildStockCard(context, stock, index);
                  },
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () => _showAddStockDialog(context, state),
                    icon: const Icon(Icons.add, size: 19),
                    label: const Text(
                      'Add Stocks',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: colors.onPrimary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _smallActionButton(
      BuildContext context, {
        required IconData icon,
        required String tooltip,
        required VoidCallback? onPressed,
        Color? color,
      }) {
    final colors = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      visualDensity: VisualDensity.compact,
      style: IconButton.styleFrom(
        backgroundColor: colors.surfaceContainerLow,
        foregroundColor: color ?? colors.onSurfaceVariant,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
      ),
      icon: Icon(icon, size: 19),
    );
  }

  Widget _buildWatchlistSelector(
      BuildContext context,
      WatchlistState state,
      ) {
    final colors = Theme.of(context).colorScheme;

    return DropdownButtonFormField<String>(
      value: state.selectedWatchlistId,
      isExpanded: true,
      dropdownColor: colors.surface,
      decoration: InputDecoration(
        labelText: 'Active watchlist',
        labelStyle: TextStyle(color: colors.onSurfaceVariant, fontSize: 12),
        filled: true,
        fillColor: colors.surfaceContainerLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(7),
          borderSide: BorderSide(color: colors.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(7),
          borderSide: BorderSide(color: colors.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(7),
          borderSide: BorderSide(color: colors.primary, width: 1.4),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
      ),
      items: state.watchlists.map((watchlist) {
        return DropdownMenuItem(
          value: watchlist.id,
          child: Text(
            watchlist.name,
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
      onChanged: (id) {
        if (id != null) {
          context.read<WatchlistBloc>().add(
            SelectWatchlistEvent(id: id),
          );
        }
      },
    );
  }

  Widget _buildStockCard(
    BuildContext context,
    Stock stock,
    int index,
  ) {
    return _WatchlistRow(
      key: ValueKey(stock.symbol),
      stock: stock,
      index: index,
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.bookmark_border,
                size: 30,
                color: colors.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Your watchlist is empty',
              style: TextStyle(
                color: colors.onSurface,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Add stocks from the 10 NSE stocks to track their prices.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: () => _showAddStockDialog(
                context,
                context.read<WatchlistBloc>().state,
              ),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Stocks'),
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateDialog(BuildContext context) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Create Watchlist'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Enter watchlist name',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = controller.text.trim();
                if (name.isEmpty) return;
                context.read<WatchlistBloc>().add(
                  CreateWatchlistEvent(name: name),
                );
                Navigator.pop(dialogContext);
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );
  }

  void _showRenameDialog(
      BuildContext context,
      WatchlistState state,
      ) {
    final selected = state.selectedWatchlist;
    if (selected == null) return;

    final controller = TextEditingController(text: selected.name);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Rename Watchlist'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = controller.text.trim();
                if (name.isEmpty) return;
                context.read<WatchlistBloc>().add(
                  RenameWatchlistEvent(
                    id: selected.id,
                    newName: name,
                  ),
                );
                Navigator.pop(dialogContext);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }


  void _showAddStockDialog(
      BuildContext context,
      WatchlistState state,
      ) {
    // Get the BLoC before opening the dialog.
    final watchlistBloc = context.read<WatchlistBloc>();

    final availableStocks = state.stocks.where((stock) {
      return !state.watchlistStocks.any(
            (item) => item.symbol == stock.symbol,
      );
    }).toList();

    showDialog(
      context: context,
      builder: (dialogContext) {
        final colors = Theme.of(dialogContext).colorScheme;

        return AlertDialog(
          title: const Text('Add Stock'),
          content: SizedBox(
            width: double.maxFinite,
            height: 350,
            child: availableStocks.isEmpty
                ? const Center(
              child: Text('All available stocks are added'),
            )
                : ListView.builder(
              itemCount: availableStocks.length,
              itemBuilder: (context, index) {
                final stock = availableStocks[index];

                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Text(
                      stock.symbol.substring(
                        0,
                        stock.symbol.length >= 2 ? 2 : 1,
                      ),
                      style: TextStyle(
                        color: colors.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  title: Text(
                    stock.symbol,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(stock.name),
                  trailing: Icon(
                    Icons.add_circle_outline,
                    color: colors.primary,
                  ),
                  onTap: () {
                    // Use the BLoC captured from WatchlistView.
                    watchlistBloc.add(
                      AddStockToWatchlistEvent(
                        symbol: stock.symbol,
                      ),
                    );

                    Navigator.pop(dialogContext);
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }


  void contextAddStock(BuildContext context, String symbol) {
    context.read<WatchlistBloc>().add(
      AddStockToWatchlistEvent(symbol: symbol),
    );
  }
}

/// One watchlist row. Static info comes from [stock]; the price, change and
/// flash come from the shared feed, bound by symbol.
class _WatchlistRow extends StatelessWidget {
  const _WatchlistRow({super.key, required this.stock, required this.index});

  final Stock stock;
  final int index;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(8);

    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: LiveQuoteBuilder(
        symbol: stock.symbol,
        builder: (context, tick) {
          final positive = tick.changePaise >= 0;
          final changeColor = positive ? Colors.green.shade700 : colors.error;

          return Material(
            color: colors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: BorderSide(color: colors.outlineVariant),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BuySellTicketScreen(
                    symbol: stock.symbol,
                    side: OrderSide.buy,
                  ),
                ),
              ),
              child: PriceFlash(
                tick: tick,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, 12, 4, 12),
                  child: Row(
                    children: [
                      ReorderableDragStartListener(
                        index: index,
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Icon(
                            Icons.drag_indicator,
                            color: colors.outline,
                            size: 21,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              stock.symbol,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: colors.onSurface,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'NSE · ${stock.name}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: colors.onSurfaceVariant,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            Money.format(tick.pricePaise),
                            style: TextStyle(
                              color: colors.onSurface,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${Money.format(tick.changePaise, signed: true)}  '
                            '(${positive ? '+' : ''}${tick.changePercent.toStringAsFixed(2)}%)',
                            style: TextStyle(
                              color: changeColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        tooltip: 'Remove stock',
                        visualDensity: VisualDensity.compact,
                        onPressed: () =>
                            context.read<WatchlistBloc>().add(
                                  RemoveStockFromWatchlistEvent(
                                    symbol: stock.symbol,
                                  ),
                                ),
                        icon: Icon(
                          Icons.close,
                          color: colors.onSurfaceVariant,
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
