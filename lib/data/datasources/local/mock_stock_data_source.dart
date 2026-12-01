


import '../../model/stock_model.dart';

class MockStockDataSource {
  List<StockModel> getStocks() {
    return const [
      StockModel(
        symbol: 'RELIANCE',
        companyName: 'Reliance Industries',
        exchange: 'NSE',
        price: 1450.00,
        previousClose: 1435.00,
        volume: 1250000,
        sector: 'Energy',
      ),
      StockModel(
        symbol: 'TCS',
        companyName: 'Tata Consultancy Services',
        exchange: 'NSE',
        price: 3250.00,
        previousClose: 3230.00,
        volume: 850000,
        sector: 'IT',
      ),
      StockModel(
        symbol: 'INFY',
        companyName: 'Infosys',
        exchange: 'NSE',
        price: 1550.00,
        previousClose: 1540.00,
        volume: 950000,
        sector: 'IT',
      ),
      StockModel(
        symbol: 'HDFCBANK',
        companyName: 'HDFC Bank',
        exchange: 'NSE',
        price: 1700.00,
        previousClose: 1690.00,
        volume: 720000,
        sector: 'Banking',
      ),
      StockModel(
        symbol: 'ICICIBANK',
        companyName: 'ICICI Bank',
        exchange: 'NSE',
        price: 1250.00,
        previousClose: 1240.00,
        volume: 680000,
        sector: 'Banking',
      ),
      StockModel(
        symbol: 'SBIN',
        companyName: 'State Bank of India',
        exchange: 'NSE',
        price: 850.00,
        previousClose: 845.00,
        volume: 1100000,
        sector: 'Banking',
      ),
      StockModel(
        symbol: 'ITC',
        companyName: 'ITC Limited',
        exchange: 'NSE',
        price: 410.00,
        previousClose: 408.00,
        volume: 560000,
        sector: 'FMCG',
      ),
      StockModel(
        symbol: 'LT',
        companyName: 'Larsen & Toubro',
        exchange: 'NSE',
        price: 3600.00,
        previousClose: 3580.00,
        volume: 430000,
        sector: 'Infrastructure',
      ),
      StockModel(
        symbol: 'BHARTIARTL',
        companyName: 'Bharti Airtel',
        exchange: 'NSE',
        price: 1850.00,
        previousClose: 1835.00,
        volume: 510000,
        sector: 'Telecom',
      ),
      StockModel(
        symbol: 'AXISBANK',
        companyName: 'Axis Bank',
        exchange: 'NSE',
        price: 1100.00,
        previousClose: 1090.00,
        volume: 490000,
        sector: 'Banking',
      ),
    ];
  }
}
