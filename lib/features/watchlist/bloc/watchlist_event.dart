
import 'package:flutter/foundation.dart';

@immutable
abstract class WatchlistEvent {}

class LoadWatchlistsEvent extends WatchlistEvent {}

class CreateWatchlistEvent extends WatchlistEvent {
  final String name;

  CreateWatchlistEvent({required this.name});
}

class RenameWatchlistEvent extends WatchlistEvent {
  final String id;
  final String newName;

  RenameWatchlistEvent({
    required this.id,
    required this.newName,
  });
}

class DeleteWatchlistEvent extends WatchlistEvent {
  final String id;

  DeleteWatchlistEvent({required this.id});
}

class SelectWatchlistEvent extends WatchlistEvent {
  final String id;

  SelectWatchlistEvent({required this.id});
}

class AddStockToWatchlistEvent extends WatchlistEvent {
  final String symbol;

  AddStockToWatchlistEvent({required this.symbol});
}

class RemoveStockFromWatchlistEvent extends WatchlistEvent {
  final String symbol;

  RemoveStockFromWatchlistEvent({required this.symbol});
}

class ReorderWatchlistStocksEvent extends WatchlistEvent {
  final int oldIndex;
  final int newIndex;

  ReorderWatchlistStocksEvent({
    required this.oldIndex,
    required this.newIndex,
  });
}
