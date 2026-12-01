
import '../../domain/entities/holding.dart';

class HoldingModel {
  final String symbol;
  final int quantity;
  final int averagePricePaise;

  const HoldingModel({
    required this.symbol,
    required this.quantity,
    required this.averagePricePaise,
  });

  factory HoldingModel.fromEntity(Holding holding) {
    return HoldingModel(
      symbol: holding.symbol,
      quantity: holding.quantity,
      averagePricePaise: holding.averagePricePaise,
    );
  }

  factory HoldingModel.fromJson(Map<String, dynamic> json) {
    return HoldingModel(
      symbol: json['symbol'] as String,
      quantity: json['quantity'] as int,
      averagePricePaise: json['averagePricePaise'] as int,
    );
  }

  Map<String, dynamic> toJson() => {
    'symbol': symbol,
    'quantity': quantity,
    'averagePricePaise': averagePricePaise,
  };

  Holding toEntity() {
    return Holding(
      symbol: symbol,
      quantity: quantity,
      averagePricePaise: averagePricePaise,
    );
  }
}
