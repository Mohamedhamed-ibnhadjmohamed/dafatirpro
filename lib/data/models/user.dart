enum UserRole { user, admin }

class User {
  final int? id;
  final String name;
  final String? phone;
  final String? email;
  final String password;
  final DateTime createdAt;
  final UserRole role;
  final bool isPro;
  final String? countryCode;
  final String? currencyCode;
  final String? avatarUrl;
  final DateTime? lastLoginAt;

  const User({
    this.id,
    required this.name,
    this.phone,
    this.email,
    required this.password,
    required this.createdAt,
    this.role = UserRole.user,
    this.isPro = false,
    this.countryCode,
    this.currencyCode,
    this.avatarUrl,
    this.lastLoginAt,
  });

  bool get isAdmin => role == UserRole.admin;

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'phone': phone,
        'email': email,
        'password': password,
        'created_at': createdAt.toIso8601String(),
        'role': role.name,
        'is_pro': isPro ? 1 : 0,
        'country_code': countryCode,
        'currency_code': currencyCode,
        'avatar_url': avatarUrl,
        'last_login_at': lastLoginAt?.toIso8601String(),
      };

  factory User.fromMap(Map<String, dynamic> map) => User(
        id: map['id'] as int?,
        name: map['name'] as String? ?? '',
        phone: map['phone'] as String? ?? '',
        email: map['email'] as String?,
        password: map['password'] as String? ?? '',
        createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ?? DateTime.now(),
        role: UserRole.values.firstWhere(
          (e) => e.name == map['role'],
          orElse: () => UserRole.user,
        ),
        isPro: (map['is_pro'] as int? ?? 0) == 1,
        countryCode: map['country_code'] as String?,
        currencyCode: map['currency_code'] as String?,
        avatarUrl: map['avatar_url'] as String?,
        lastLoginAt: map['last_login_at'] != null ? DateTime.tryParse(map['last_login_at'] as String) : null,
      );

  User copyWith({
    int? id,
    String? name,
    String? phone,
    String? email,
    String? password,
    DateTime? createdAt,
    UserRole? role,
    bool? isPro,
    String? countryCode,
    String? currencyCode,
    String? avatarUrl,
    DateTime? lastLoginAt,
  }) =>
      User(
        id: id ?? this.id,
        name: name ?? this.name,
        phone: phone ?? this.phone,
        email: email ?? this.email,
        password: password ?? this.password,
        createdAt: createdAt ?? this.createdAt,
        role: role ?? this.role,
        isPro: isPro ?? this.isPro,
        countryCode: countryCode ?? this.countryCode,
        currencyCode: currencyCode ?? this.currencyCode,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is User && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
