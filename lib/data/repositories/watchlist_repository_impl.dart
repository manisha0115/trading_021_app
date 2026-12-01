
import '../../domain/entities/watchlist.dart';
import '../../domain/repositories/watchlist_repository.dart';
import '../datasources/local/watchlist_local_data_source.dart';
import '../model/watchlist_model.dart';

class WatchlistRepositoryImpl implements WatchlistRepository {
  final WatchlistLocalDataSource localDataSource;

  WatchlistRepositoryImpl({
    required this.localDataSource,
  });

  @override
  Future<List<Watchlist>> getWatchlists() async {
    final models = await localDataSource.getWatchlists();

    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<void> saveWatchlists(List<Watchlist> watchlists) async {
    final models = watchlists
        .map((watchlist) => WatchlistModel.fromEntity(watchlist))
        .toList();

    await localDataSource.saveWatchlists(models);
  }
}
