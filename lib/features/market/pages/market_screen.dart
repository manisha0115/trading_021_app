
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../di/injection.dart';
import '../../../domain/entities/price_tick.dart';
import '../../../domain/entities/stock.dart';
import '../../../domain/repositories/market_repository.dart';
import '../../stock_detail/pages/stock_details_screen.dart';
import '../../shared/widgets/live_quote_builder.dart';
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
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
                style: theme.textTheme.titleSmall?.copyWith(
                  color: colors.onPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Market Overview',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<int>(
            tooltip: 'Debug: tick rate',
            icon: const Icon(Icons.speed),
            initialValue: getIt<MarketRepository>().ticksPerSecondPerStock,
            onSelected: (rate) => getIt<MarketRepository>().setTickRate(rate),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 1, child: Text('1 tick/s/stock (10/s total)')),
              PopupMenuItem(value: 5, child: Text('5 ticks/s/stock (50/s total)')),
              PopupMenuItem(value: 10, child: Text('10 ticks/s/stock (100/s total)')),
              PopupMenuItem(value: 20, child: Text('20 ticks/s/stock (200/s total)')),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: colors.tertiaryContainer,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.bolt,
                      size: 15,
                      color: colors.onTertiaryContainer,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      'Live',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onTertiaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: BlocBuilder<MarketBloc, MarketState>(
        // Ticks only change prices; rows listen to the feed themselves, so the
        // list is rebuilt only when its structure or header counts change.
        buildWhen: (prev, curr) =>
            prev.isLoading != curr.isLoading ||
            prev.errorMessage != curr.errorMessage ||
            prev.filter != curr.filter ||
            prev.searchQuery != curr.searchQuery ||
            prev.gainersCount != curr.gainersCount ||
            prev.losersCount != curr.losersCount ||
            !listEquals(prev.visibleSymbols, curr.visibleSymbols),
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state.errorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  state.errorMessage!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.error),
                ),
              ),
            );
          }

          final stocks = state.visibleStocks;
          final gainers =
              stocks.where((stock) => stock.changePaise > 0).length;
          final losers =
              stocks.where((stock) => stock.changePaise < 0).length;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
            children: [
              _buildMarketIndices(context),
              const SizedBox(height: 16),

              _sectionHeader(
                context,
                title: 'Market Stocks',
                trailing: '${stocks.length} NSE equities',
              ),
              const SizedBox(height: 10),

              _buildSearch(context, colors),
              const SizedBox(height: 12),

              _buildFilters(context, state),
              const SizedBox(height: 14),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  children: [
                    Text(
                      'NSE EQUITIES · SINGLE FEED',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        letterSpacing: 0.45,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '$gainers Up',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: const Color(0xFF047857),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 7),
                      child: Text(
                        '·',
                        style: TextStyle(color: colors.outline),
                      ),
                    ),
                    Text(
                      '$losers Down',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: const Color(0xFFBA1A1A),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              if (stocks.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 44),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.search_off_rounded,
                          size: 34,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'No stocks found',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...stocks.map(
                      (stock) => _LiveStockPriceTile(
                    key: ValueKey(stock.symbol),
                    symbol: stock.symbol,
                    name: stock.name,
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
            value: '24,368.40',
            change: '+0.64%',
            positive: true,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _indexCard(
            context: context,
            name: 'SENSEX',
            value: '80,142.15',
            change: '+0.58%',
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        borderRadius: BorderRadius.circular(9),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => IndexDetailsScreen(indexName: name),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 11, 12, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      name,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.35,
                      ),
                    ),
                  ),
                  Text(
                    change,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: positive
                          ? const Color(0xFF047857)
                          : const Color(0xFFBA1A1A),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(
      BuildContext context, {
        required String title,
        required String trailing,
      }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      children: [
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const Spacer(),
        Text(
          trailing,
          style: theme.textTheme.labelSmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildSearch(BuildContext context, ColorScheme colors) {
    return TextField(
      onChanged: (value) {
        context.read<MarketBloc>().add(
          SearchStocksEvent(query: value),
        );
      },
      style: TextStyle(color: colors.onSurface),
      decoration: InputDecoration(
        hintText: 'Search company or symbol',
        hintStyle: TextStyle(color: colors.onSurfaceVariant),
        prefixIcon: Icon(
          Icons.search,
          color: colors.onSurfaceVariant,
        ),
        filled: true,
        fillColor: colors.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: colors.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: colors.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: colors.primary, width: 1.3),
        ),
      ),
    );
  }

  Widget _buildFilters(BuildContext context, MarketState state) {
    final colors = Theme.of(context).colorScheme;

    final filters = [
      {'label': 'All', 'value': MarketFilter.all},
      {'label': 'Gainers', 'value': MarketFilter.gainers},
      {'label': 'Losers', 'value': MarketFilter.losers},

    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          final value = filter['value'] as MarketFilter;
          final selected = state.filter == value;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(filter['label'] as String),
              selected: selected,
              showCheckmark: false,
              selectedColor: colors.primary,
              backgroundColor: colors.surface,
              labelStyle: TextStyle(
                color: selected
                    ? colors.onPrimary
                    : colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
              side: BorderSide(
                color: selected
                    ? colors.primary
                    : colors.outlineVariant,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(7),
              ),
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

class _LiveStockPriceTile extends StatelessWidget {
  final String symbol;
  final String name;
  final VoidCallback onTap;

  const _LiveStockPriceTile({
    super.key,
    required this.symbol,
    required this.name,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return LiveQuoteBuilder(
      symbol: symbol,
      builder: (context, tick) => _StockPriceTile(
        symbol: symbol,
        name: name,
        price: tick.pricePaise / 100,
        changePercent: tick.changePercent,
        changePaise: tick.changePaise,
        tick: tick,
        onTap: onTap,
      ),
    );
  }
}

class _StockPriceTile extends StatelessWidget {
  final String symbol;
  final String name;
  final double price;
  final double changePercent;
  final int changePaise;
  final VoidCallback onTap;
  final PriceTick? tick;

  const _StockPriceTile({
    required this.symbol,
    required this.name,
    required this.price,
    required this.changePercent,
    required this.changePaise,
    required this.onTap,
    this.tick,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final isGain = changePaise >= 0;

    final isDark = theme.brightness == Brightness.dark;

    final movementColor = isGain
        ? (isDark
        ? const Color(0xFF69E6A6)
        : const Color(0xFF047857))
        : (isDark
        ? const Color(0xFFFF8585)
        : const Color(0xFFBA1A1A));

    final movementContainer = isGain
        ? (isDark
        ? const Color(0xFF174B35)
        : const Color(0xFFBDFFDF))
        : (isDark
        ? const Color(0xFF542B30)
        : const Color(0xFFFFDAD6));

    final sign = isGain ? '+' : '-';

    final flashColor = tick?.direction == PriceDirection.up
        ? (isDark
        ? const Color(0xFF174B35)
        : const Color(0xFFBDFFDF))
        : tick?.direction == PriceDirection.down
        ? (isDark
        ? const Color(0xFF542B30)
        : const Color(0xFFFFDAD6))
        : colors.surface;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: colors.surface,
        borderRadius: BorderRadius.circular(7),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(7),
          child: TweenAnimationBuilder<Color?>(
            key: ValueKey(tick?.timestamp),
            duration: const Duration(milliseconds: 500),
            tween: ColorTween(
              begin: tick == null ? colors.surface : flashColor,
              end: colors.surface,
            ),
            builder: (context, animatedColor, child) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: animatedColor,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(color: colors.outlineVariant),
                ),
                child: child,
              );
            },
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: colors.outlineVariant),
                  ),
                  child: Text(
                    symbol.length > 2
                        ? symbol.substring(0, 2)
                        : symbol,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        symbol,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'NSE · $name',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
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
                      '₹${price.toStringAsFixed(2)}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$sign₹${(changePaise.abs() / 100).toStringAsFixed(2)}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: movementColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 9),
                Container(
                  constraints: const BoxConstraints(minWidth: 64),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: movementContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${isGain ? '+' : ''}${changePercent.toStringAsFixed(2)}%',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: movementColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
