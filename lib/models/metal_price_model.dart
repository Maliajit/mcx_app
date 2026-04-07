class MetalPriceModel {
  final String symbol;
  final String name;
  final double currentPrice;
  final double previousPrice;
  final double changePercent;
  final double high;
  final double low;
  final String unit;
  final DateTime lastUpdated;

  MetalPriceModel({
    required this.symbol,
    required this.name,
    required this.currentPrice,
    required this.previousPrice,
    required this.changePercent,
    required this.high,
    required this.low,
    required this.unit,
    required this.lastUpdated,
  });

  double get change => currentPrice - previousPrice;
  bool get isPositive => change >= 0;

  factory MetalPriceModel.fromJson(Map<String, dynamic> json) {
    return MetalPriceModel(
      symbol: json['symbol'] as String,
      name: json['name'] as String,
      currentPrice: (json['current_price'] as num).toDouble(),
      previousPrice: (json['previous_price'] as num).toDouble(),
      changePercent: (json['change_percent'] as num).toDouble(),
      high: (json['high'] as num).toDouble(),
      low: (json['low'] as num).toDouble(),
      unit: json['unit'] as String,
      lastUpdated: DateTime.parse(json['last_updated'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'symbol': symbol,
      'name': name,
      'current_price': currentPrice,
      'previous_price': previousPrice,
      'change_percent': changePercent,
      'high': high,
      'low': low,
      'unit': unit,
      'last_updated': lastUpdated.toIso8601String(),
    };
  }
}
