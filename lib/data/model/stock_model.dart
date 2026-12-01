
import '../../domain/entities/stock.dart';

class StockModel {
  final String symbol;
  final String companyName;
  final String exchange;
  final double price;
  final double previousClose;
  final int volume;
  final String sector;

  const StockModel({
    required this.symbol,
    required this.companyName,
    required this.exchange,
    required this.price,
    required this.previousClose,
    required this.volume,
    required this.sector,
  });

  double get change => price - previousClose;

  double get changePercentage {
    if (previousClose == 0) return 0;
    return (change / previousClose) * 100;
  }

  Map<String, dynamic> toJson() {
    return {
      'symbol': symbol,
      'companyName': companyName,
      'exchange': exchange,
      'price': price,
      'previousClose': previousClose,
      'volume': volume,
      'sector': sector,
    };
  }

  factory StockModel.fromJson(Map<String, dynamic> json) {
    return StockModel(
      symbol: json['symbol'] ?? '',
      companyName: json['companyName'] ?? '',
      exchange: json['exchange'] ?? 'NSE',
      price: (json['price'] as num).toDouble(),
      previousClose: (json['previousClose'] as num).toDouble(),
      volume: json['volume'] ?? 0,
      sector: json['sector'] ?? '',
    );
  }

  // Convert StockModel to domain Stock entity
  Stock toEntity() {
    return Stock(
      symbol: symbol,
      name: companyName,
      exchange: exchange,
      pricePaise: (price * 100).round(),
      previousClosePaise: (previousClose * 100).round(),
      volume: volume,
    );
  }
}
