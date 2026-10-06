import 'package:flutter/material.dart';

class EntryCategory {
  final String key;
  final IconData icon;
  final Color color;
  final String defaultType;

  const EntryCategory({
    required this.key,
    required this.icon,
    required this.color,
    this.defaultType = 'expense',
  });

  static const List<EntryCategory> all = [
    EntryCategory(key: 'food', icon: Icons.fastfood, color: Colors.orange),
    EntryCategory(key: 'transport', icon: Icons.directions_car, color: Colors.blue),
    EntryCategory(key: 'studies', icon: Icons.school, color: Colors.purple),
    EntryCategory(key: 'health', icon: Icons.local_hospital, color: Colors.red),
    EntryCategory(key: 'leisure', icon: Icons.sports_esports, color: Colors.green),
    EntryCategory(key: 'subscriptions', icon: Icons.subscriptions, color: Colors.teal),
  ];

  static final _map = {for (final c in all) c.key: c};

  static EntryCategory? fromKey(String? key) => key != null ? _map[key] : null;

  String localizedName(String langCode) {
    final names = {
      'food': {'fr': 'Alimentation', 'en': 'Food', 'ar': 'طعام'},
      'transport': {'fr': 'Transport', 'en': 'Transport', 'ar': 'مواصلات'},
      'studies': {'fr': 'Études', 'en': 'Studies', 'ar': 'دراسة'},
      'health': {'fr': 'Santé', 'en': 'Health', 'ar': 'صحة'},
      'leisure': {'fr': 'Loisirs', 'en': 'Leisure', 'ar': 'ترفيه'},
      'subscriptions': {'fr': 'Abonnements', 'en': 'Subscriptions', 'ar': 'اشتراكات'},
    };
    return names[key]?[langCode] ?? names[key]?['fr'] ?? key;
  }
}
