
import 'package:equatable/equatable.dart';

enum PortfolioSort {
  profitLoss,
  symbol,
  currentValue,
}

abstract class PortfolioEvent extends Equatable {
  const PortfolioEvent();

  @override
  List<Object?> get props => [];
}

class LoadPortfolioEvent extends PortfolioEvent {
  const LoadPortfolioEvent();
}

class ChangePortfolioSortEvent extends PortfolioEvent {
  final PortfolioSort sort;

  const ChangePortfolioSortEvent(this.sort);

  @override
  List<Object?> get props => [sort];
}
