class Ledger {
  int? id;

  /// 👤 propriétaire du cahier
  int userId;

  String name;
  String? description;
  String color;
  String icon;
  String createdAt;

  Ledger({
    this.id,
    required this.userId,
    required this.name,
    this.description,
    required this.color,
    required this.icon,
    required this.createdAt,
  });

  /// 🔄 Objet -> Map (SQLite)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'description': description,
      'color': color,
      'icon': icon,
      'created_at': createdAt,
    };
  }

  /// 🔄 Map -> Objet
  factory Ledger.fromMap(Map<String, dynamic> map) {
    return Ledger(
      id: map['id'],
      userId: map['user_id'],
      name: map['name'],
      description: map['description'],
      color: map['color'],
      icon: map['icon'],
      createdAt: map['created_at'],
    );
  }
}