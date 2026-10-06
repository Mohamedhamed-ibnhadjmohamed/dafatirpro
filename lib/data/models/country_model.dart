class CountryModel {
  final String code;
  final String name;
  final String currencyCode;
  final String phoneCode;

  const CountryModel({
    required this.code,
    required this.name,
    required this.currencyCode,
    required this.phoneCode,
  });

  String get flagEmoji {
    final codeUnits = code.codeUnits.map((c) => c - 0x41 + 0x1F1E6);
    return String.fromCharCodes(codeUnits);
  }

  Map<String, dynamic> toMap() => {
        'code': code,
        'name': name,
        'currency_code': currencyCode,
        'phone_code': phoneCode,
      };

  factory CountryModel.fromMap(Map<String, dynamic> map) => CountryModel(
        code: map['code'] as String? ?? '',
        name: map['name'] as String? ?? '',
        currencyCode: map['currency_code'] as String? ?? '',
        phoneCode: map['phone_code'] as String? ?? '',
      );

  CountryModel copyWith({
    String? code,
    String? name,
    String? currencyCode,
    String? phoneCode,
  }) =>
      CountryModel(
        code: code ?? this.code,
        name: name ?? this.name,
        currencyCode: currencyCode ?? this.currencyCode,
        phoneCode: phoneCode ?? this.phoneCode,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is CountryModel && code == other.code && name == other.name;

  @override
  int get hashCode => Object.hash(code, name);
}
