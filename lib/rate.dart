class CurrencyRate {
  final String base;
  final Map<String, double> rates;
  final DateTime? updatedAt;
  final bool isCached;

  const CurrencyRate({
    required this.base,
    required this.rates,
    this.updatedAt,
    this.isCached = false,
  });

  factory CurrencyRate.fromJson(Map<String, dynamic> json) {
    if (json['result'] != 'success') {
      throw const FormatException('API result != success');
    }
    
    final rawBase = json['base_code'];
    if (rawBase is! String || rawBase.isEmpty) {
      throw const FormatException('Нет base_code');
    }
    final base = rawBase;

    final rawRates = json['rates'];
    if (rawRates is! Map) {
      throw const FormatException('Нет rates');
    }

    final rates = <String, double>{};
    rawRates.forEach((key, value) {
      if (value is! num) return;
      rates[key.toString()] = value.toDouble();
    });

    final rawUnix = json['time_last_update_unix'];
    
    final updatedAt = rawUnix is num ? DateTime.fromMillisecondsSinceEpoch((rawUnix * 1000).toInt(),isUtc: true,).toLocal(): null;

    return CurrencyRate(
      base: base,
      rates: rates,
      updatedAt: updatedAt,
    );
  }
  CurrencyRate copyWith({bool? isCached}) {
    return CurrencyRate(
      base: base,
      rates: rates,
      updatedAt: updatedAt,
      isCached: isCached ?? this.isCached,
    );
  }
  double? rateFor(String code) => rates[code];
}