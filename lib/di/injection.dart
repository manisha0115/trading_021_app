
import 'package:get_it/get_it.dart';

import '../data/datasources/local/local_trading_data_source.dart';
import '../data/datasources/local/mock_stock_data_source.dart';
import '../data/datasources/local/watchlist_local_data_source.dart';
import '../data/datasources/market/mock_price_feed.dart';
import '../data/repositories/market_repository_impl.dart';
import '../data/repositories/trading_repository_impl.dart';
import '../data/repositories/watchlist_repository_impl.dart';
import '../domain/repositories/market_repository.dart';
import '../domain/repositories/trading_repository.dart';
import '../domain/repositories/watchlist_repository.dart';

final getIt = GetIt.instance;

void setupDependencies() {
  // 1. Stock data source
  if (!getIt.isRegistered<MockStockDataSource>()) {
    getIt.registerLazySingleton<MockStockDataSource>(
          () => MockStockDataSource(),
    );
  }

  // 2. Shared mock price feed
  if (!getIt.isRegistered<MockPriceFeed>()) {
    getIt.registerLazySingleton<MockPriceFeed>(
          () => MockPriceFeed(
        stocks: getIt<MockStockDataSource>()
            .getStocks()
            .map((model) => model.toEntity())
            .toList(),
      ),
    );
  }

  // 3. Market repository
  if (!getIt.isRegistered<MarketRepository>()) {
    getIt.registerLazySingleton<MarketRepository>(
          () => MarketRepositoryImpl(
        stockDataSource: getIt<MockStockDataSource>(),
        priceFeed: getIt<MockPriceFeed>(),
      ),
    );
  }

  // 4. Watchlist data source
  if (!getIt.isRegistered<WatchlistLocalDataSource>()) {
    getIt.registerLazySingleton<WatchlistLocalDataSource>(
          () => WatchlistLocalDataSource(),
    );
  }

  // 5. Watchlist repository
  if (!getIt.isRegistered<WatchlistRepository>()) {
    getIt.registerLazySingleton<WatchlistRepository>(
          () => WatchlistRepositoryImpl(
        localDataSource: getIt<WatchlistLocalDataSource>(),
      ),
    );
  }

  // 6. Trading data source
  if (!getIt.isRegistered<LocalTradingDataSource>()) {
    getIt.registerLazySingleton<LocalTradingDataSource>(
          () => LocalTradingDataSource(),
    );
  }

  // 7. Trading repository
  if (!getIt.isRegistered<TradingRepository>()) {
    getIt.registerLazySingleton<TradingRepository>(
          () => TradingRepositoryImpl(
        localDataSource: getIt<LocalTradingDataSource>(),
        marketRepository: getIt<MarketRepository>(),
      ),
    );
  }
}
