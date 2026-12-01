
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../di/injection.dart';
import '../../../domain/repositories/market_repository.dart';
import '../../stock_detail/pages/stock_details_screen.dart';
import '../bloc/market_bloc.dart';
import '../bloc/market_event.dart';
import '../bloc/market_state.dart';
import 'index_details_screen.dart';

class MarketScreen extends StatelessWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MarketBloc(
        marketRepository: getIt<MarketRepository>(),
      )..add(LoadMarketEvent()),
      child: const MarketView(),
    );
  }
}

class MarketView extends StatelessWidget {
  const MarketView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          'Trading App',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),
      body: BlocBuilder<MarketBloc, MarketState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state.errorMessage != null) {
            return Center(
              child: Text(state.errorMessage!),
            );
          }

          return Column(
            children: [
              // Market index cards
              _buildMarketIndices(context),

              // Stock heading
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Market Stocks',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${state.visibleStocks.length} Stocks',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),

              // Search
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  onChanged: (value) {
                    context.read<MarketBloc>().add(
                      SearchStocksEvent(query: value),
                    );
                  },
                  decoration: InputDecoration(
                    hintText: 'Search company or symbol',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Filters
              _buildFilters(context, state),

              const SizedBox(height: 8),

              // Stock list
              Expanded(
                child: state.visibleStocks.isEmpty
                    ? const Center(
                  child: Text('No stocks found'),
                )
                    : ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                  ),
                  itemCount: state.visibleStocks.length,
                  itemBuilder: (context, index) {
                    final stock = state.visibleStocks[index];
                    final isPositive = stock.changePaise >= 0;

                    return Card(
                      color: Colors.white,
                      elevation: 0,
                      margin: const EdgeInsets.symmetric(
                        vertical: 5,
                      ),
                      child: ListTile(
                        contentPadding:
                        const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 5,
                        ),
                        leading: CircleAvatar(
                          backgroundColor:
                          const Color(0xFFE3F2FD),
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
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          stock.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Column(
                          mainAxisAlignment:
                          MainAxisAlignment.center,
                          crossAxisAlignment:
                          CrossAxisAlignment.end,
                          children: [
                            Text(
                              '₹${stock.price.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${isPositive ? '+' : ''}'
                                  '${stock.changePercent.toStringAsFixed(2)}%',
                              style: TextStyle(
                                color: isPositive
                                    ? Colors.green
                                    : Colors.red,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => StockDetailsScreen(
                                symbol: stock.symbol,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }



  Widget _buildMarketIndices(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _indexCard(
            context: context,
            name: 'NIFTY 50',
            value: '26,250.30',
            change: '+0.85%',
            positive: true,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _indexCard(
            context: context,
            name: 'SENSEX',
            value: '85,400.50',
            change: '+0.72%',
            positive: true,
          ),
        ),
      ],
    );
  }

  Widget _indexCard({
    required BuildContext context,
    required String name,
    required String value,
    required String change,
    required bool positive,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => IndexDetailsScreen(indexName: name),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              change,
              style: TextStyle(
                color: positive ? Colors.green : Colors.red,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'View Chart →',
              style: TextStyle(
                color: Colors.blue,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }






  Widget _buildFilters(
      BuildContext context,
      MarketState state,
      ) {
    final filters = [
      {'label': 'All', 'value': MarketFilter.all},
      {'label': 'Gainers', 'value': MarketFilter.gainers},
      {'label': 'Losers', 'value': MarketFilter.losers},
      {'label': 'Watchlist', 'value': MarketFilter.watchlist},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: filters.map((filter) {
          final value = filter['value'] as MarketFilter;
          final selected = state.filter == value;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(filter['label'] as String),
              selected: selected,
              onSelected: (_) {
                context.read<MarketBloc>().add(
                  ChangeMarketFilterEvent(filter: value),
                );
              },
            ),
          );
        }).toList(),
      ),
    );
  }
}
