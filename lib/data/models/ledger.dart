class Ledger {
  final int? id;
  final int userId;
  final String name;
  final String? description;
  final String color;
  final String icon;
  final DateTime createdAt;
  final double? budget;
  final bool isArchived;
  final DateTime? updatedAt;

  const Ledger({
    this.id,
    required this.userId,
    required this.name,
    this.description,
    required this.color,
    required this.icon,
    required this.createdAt,
    this.budget,
    this.isArchived = false,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_id': userId,
        'name': name,
        'description': description,
        'color': color,
        'icon': icon,
        'created_at': createdAt.toIso8601String(),
        'budget': budget,
        'is_archived': isArchived ? 1 : 0,
        'updated_at': updatedAt?.toIso8601String(),
      };

  factory Ledger.fromMap(Map<String, dynamic> map) => Ledger(
        id: map['id'] as int?,
        userId: map['user_id'] as int? ?? 0,
        name: map['name'] as String? ?? '',
        description: map['description'] as String?,
        color: map['color'] as String? ?? '#006F7B',
        icon: map['icon'] as String? ?? 'book',
        createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ?? DateTime.now(),
        budget: (map['budget'] as num?)?.toDouble(),
        isArchived: (map['is_archived'] as int? ?? 0) == 1,
        updatedAt: map['updated_at'] != null ? DateTime.tryParse(map['updated_at'] as String) : null,
      );

  Ledger copyWith({
    int? id,
    int? userId,
    String? name,
    String? description,
    String? color,
    String? icon,
    DateTime? createdAt,
    double? budget,
    bool? isArchived,
    DateTime? updatedAt,
  }) =>
      Ledger(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        name: name ?? this.name,
        description: description ?? this.description,
        color: color ?? this.color,
        icon: icon ?? this.icon,
        createdAt: createdAt ?? this.createdAt,
        budget: budget ?? this.budget,
        isArchived: isArchived ?? this.isArchived,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Ledger && id == other.id && userId == other.userId && name == other.name;

  @override
  int get hashCode => Object.hash(id, userId, name);
}
