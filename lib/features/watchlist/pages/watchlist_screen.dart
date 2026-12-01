
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../di/injection.dart';
import '../../../domain/entities/stock.dart';
import '../../../domain/repositories/market_repository.dart';
import '../../../domain/repositories/watchlist_repository.dart';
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
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text(
          'My Watchlist',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        actions: [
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
              _buildWatchlistSelector(context, state),

              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Stocks',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${stocks.length} stocks',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: stocks.isEmpty
                    ? _buildEmptyState(context)
                    : ReorderableListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                  ),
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

                    return _buildStockCard(
                      context,
                      stock,
                      index,
                    );
                  },
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () => _showAddStockDialog(context, state),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Stock'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1565C0),
                      foregroundColor: Colors.white,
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

  Widget _buildWatchlistSelector(
      BuildContext context,
      WatchlistState state,
      ) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<String>(
              value: state.selectedWatchlistId,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Select Watchlist',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
              ),
              items: state.watchlists.map((watchlist) {
                return DropdownMenuItem(
                  value: watchlist.id,
                  child: Text(watchlist.name),
                );
              }).toList(),
              onChanged: (id) {
                if (id != null) {
                  context.read<WatchlistBloc>().add(
                    SelectWatchlistEvent(id: id),
                  );
                }
              },
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Rename watchlist',
            onPressed: () => _showRenameDialog(context, state),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete watchlist',
            onPressed: state.watchlists.length <= 1
                ? null
                : () {
              final selected = state.selectedWatchlist;
              if (selected != null) {
                context.read<WatchlistBloc>().add(
                  DeleteWatchlistEvent(id: selected.id),
                );
              }
            },
            icon: const Icon(Icons.delete_outline, color: Colors.red),
          ),
        ],
      ),
    );
  }

  Widget _buildStockCard(
      BuildContext context,
      Stock stock,
      int index,
      ) {
    final positive = stock.changePaise >= 0;

    return Card(
      key: ValueKey(stock.symbol),
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 6,
        ),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFE3F2FD),
          child: Text(
            stock.symbol.substring(0, 1),
            style: const TextStyle(
              color: Color(0xFF1565C0),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          stock.symbol,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          stock.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '₹${stock.price.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${positive ? '+' : ''}'
                      '${stock.changePercent.toStringAsFixed(2)}%',
                  style: TextStyle(
                    color: positive ? Colors.green : Colors.red,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            IconButton(
              tooltip: 'Remove stock',
              onPressed: () {
                context.read<WatchlistBloc>().add(
                  RemoveStockFromWatchlistEvent(
                    symbol: stock.symbol,
                  ),
                );
              },
              icon: const Icon(
                Icons.close,
                color: Colors.grey,
                size: 20,
              ),
            ),
            const Icon(Icons.drag_handle, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.star_border,
            size: 60,
            color: Colors.grey,
          ),
          const SizedBox(height: 12),
          const Text(
            'Your watchlist is empty',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Add stocks to track their prices',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => _showAddStockDialog(
              context,
              context.read<WatchlistBloc>().state,
            ),
            child: const Text('Add Stocks'),
          ),
        ],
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
    final availableStocks = state.stocks.where((stock) {
      return !state.watchlistStocks.any(
            (item) => item.symbol == stock.symbol,
      );
    }).toList();

    showDialog(
      context: context,
      builder: (dialogContext) {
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
                  title: Text(stock.symbol),
                  subtitle: Text(stock.name),
                  trailing: const Icon(
                    Icons.add_circle_outline,
                    color: Colors.blue,
                  ),
                  onTap: () {
                    this.contextAddStock(
                      context,
                      stock.symbol,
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
