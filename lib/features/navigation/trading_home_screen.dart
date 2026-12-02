
import 'package:flutter/material.dart';

import '../market/pages/market_screen.dart';
import '../orders/pages/orders_screen.dart';
import '../portfolio/pages/portfolio_screen.dart';
import '../watchlist/pages/watchlist_screen.dart';

class TradingHomeScreen extends StatefulWidget {
  const TradingHomeScreen({super.key});

  @override
  State<TradingHomeScreen> createState() => _TradingHomeScreenState();
}

class _TradingHomeScreenState extends State<TradingHomeScreen> {
  int selectedIndex = 0;

  int ordersRefreshKey = 0;
  int portfolioRefreshKey = 0;

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      const MarketScreen(),
      const WatchlistScreen(),
      PortfolioScreen(
        key: ValueKey(portfolioRefreshKey),
      ),
      OrdersScreen(
        key: ValueKey(ordersRefreshKey),
      ),
    ];

    return PopScope(
      // Allow app exit only when Market is selected.
      canPop: selectedIndex == 0,

      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && selectedIndex != 0) {
          setState(() {
            selectedIndex = 0;
          });
        }
      },

      child: Scaffold(
        body: IndexedStack(
          index: selectedIndex,
          children: screens,
        ),

        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedIndex,

          onDestinationSelected: (index) {
            setState(() {
              selectedIndex = index;

              if (index == 2) {
                portfolioRefreshKey++;
              }

              if (index == 3) {
                ordersRefreshKey++;
              }
            });
          },

          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.show_chart),
              label: 'Market',
            ),
            NavigationDestination(
              icon: Icon(Icons.star_border),
              selectedIcon: Icon(Icons.star),
              label: 'Watchlist',
            ),
            NavigationDestination(
              icon: Icon(Icons.pie_chart_outline),
              selectedIcon: Icon(Icons.pie_chart),
              label: 'Portfolio',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long),
              label: 'Orders',
            ),
          ],
        ),
      ),
    );
  }
}
