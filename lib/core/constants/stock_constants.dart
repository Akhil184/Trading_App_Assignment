
import '../../data/models/stock_model.dart';

class StockConstants {
  StockConstants._();

  static const List<StockModel> stocks = [
    StockModel(
      symbol: 'RELIANCE',
      companyName: 'Reliance Industries',
      pricePaise: 1250000,
      previousClosePaise: 1240000,
    ),
    StockModel(
      symbol: 'TCS',
      companyName: 'Tata Consultancy Services',
      pricePaise: 3500000,
      previousClosePaise: 3480000,
    ),
    StockModel(
      symbol: 'INFY',
      companyName: 'Infosys',
      pricePaise: 1800000,
      previousClosePaise: 1780000,
    ),
    StockModel(
      symbol: 'HDFCBANK',
      companyName: 'HDFC Bank',
      pricePaise: 1700000,
      previousClosePaise: 1690000,
    ),
    StockModel(
      symbol: 'ICICIBANK',
      companyName: 'ICICI Bank',
      pricePaise: 1250000,
      previousClosePaise: 1245000,
    ),
    StockModel(
      symbol: 'SBIN',
      companyName: 'State Bank of India',
      pricePaise: 800000,
      previousClosePaise: 795000,
    ),
    StockModel(
      symbol: 'ITC',
      companyName: 'ITC Limited',
      pricePaise: 450000,
      previousClosePaise: 448000,
    ),
    StockModel(
      symbol: 'LT',
      companyName: 'Larsen & Toubro',
      pricePaise: 3600000,
      previousClosePaise: 3580000,
    ),
    StockModel(
      symbol: 'BHARTIARTL',
      companyName: 'Bharti Airtel',
      pricePaise: 1900000,
      previousClosePaise: 1880000,
    ),
    StockModel(
      symbol: 'AXISBANK',
      companyName: 'Axis Bank',
      pricePaise: 1100000,
      previousClosePaise: 1090000,
    ),
  ];
}
