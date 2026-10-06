class CurrencyModel {
  final String code;
  final String name;
  final String symbol;
  final int decimals;

  const CurrencyModel({
    required this.code,
    required this.name,
    required this.symbol,
    this.decimals = 2,
  });

  Map<String, dynamic> toMap() => {
        'code': code,
        'name': name,
        'symbol': symbol,
        'decimals': decimals,
      };

  factory CurrencyModel.fromMap(Map<String, dynamic> map) => CurrencyModel(
        code: map['code'] as String? ?? '',
        name: map['name'] as String? ?? '',
        symbol: map['symbol'] as String? ?? '',
        decimals: map['decimals'] as int? ?? 2,
      );

  CurrencyModel copyWith({
    String? code,
    String? name,
    String? symbol,
    int? decimals,
  }) =>
      CurrencyModel(
        code: code ?? this.code,
        name: name ?? this.name,
        symbol: symbol ?? this.symbol,
        decimals: decimals ?? this.decimals,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is CurrencyModel && code == other.code && name == other.name && symbol == other.symbol;

  @override
  int get hashCode => Object.hash(code, name, symbol);
}
