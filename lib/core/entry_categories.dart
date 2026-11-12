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
    EntryCategory(
      key: 'food',
      icon: Icons.restaurant_outlined,
      color: Color(0xFFB4502A),
    ),
    EntryCategory(
      key: 'transport',
      icon: Icons.directions_car_outlined,
      color: Color(0xFF4E7A6A),
    ),
    EntryCategory(
      key: 'studies',
      icon: Icons.school_outlined,
      color: Color(0xFF7A5F8A),
    ),
    EntryCategory(
      key: 'health',
      icon: Icons.medical_services_outlined,
      color: Color(0xFFB04434),
    ),
    EntryCategory(
      key: 'leisure',
      icon: Icons.sports_esports_outlined,
      color: Color(0xFF2E6B4F),
    ),
    EntryCategory(
      key: 'subscriptions',
      icon: Icons.subscriptions_outlined,
      color: Color(0xFFB07C22),
    ),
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
