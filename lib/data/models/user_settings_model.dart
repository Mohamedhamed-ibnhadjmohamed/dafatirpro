class UserSettingsModel {
  final int userId;
  final String countryCode;
  final String currencyCode;

  const UserSettingsModel({
    required this.userId,
    this.countryCode = 'TN',
    this.currencyCode = 'TND',
  });

  Map<String, dynamic> toMap() => {
        'user_id': userId,
        'country_code': countryCode,
        'currency_code': currencyCode,
      };

  factory UserSettingsModel.fromMap(Map<String, dynamic> map) => UserSettingsModel(
        userId: map['user_id'] as int? ?? 0,
        countryCode: map['country_code'] as String? ?? 'TN',
        currencyCode: map['currency_code'] as String? ?? 'TND',
      );

  UserSettingsModel copyWith({
    int? userId,
    String? countryCode,
    String? currencyCode,
  }) =>
      UserSettingsModel(
        userId: userId ?? this.userId,
        countryCode: countryCode ?? this.countryCode,
        currencyCode: currencyCode ?? this.currencyCode,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserSettingsModel && userId == other.userId && countryCode == other.countryCode && currencyCode == other.currencyCode;

  @override
  int get hashCode => Object.hash(userId, countryCode, currencyCode);
}
