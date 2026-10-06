import 'package:flutter/material.dart';
import 'app_theme.dart';

/// Correspondance entre les clés d'icônes (string) et les icônes Material Design.
/// Utilisé pour associer une icône personnalisée à chaque cahier.
const Map<String, IconData> ledgerIconMap = {
  'wallet': Icons.account_balance_wallet,
  'shopping': Icons.shopping_cart,
  'home': Icons.home,
  'car': Icons.directions_car,
  'food': Icons.restaurant,
  'travel': Icons.flight,
  'school': Icons.school,
  'health': Icons.medical_services,
  'games': Icons.sports_esports,
  'work': Icons.work,
  'fitness': Icons.fitness_center,
  'pets': Icons.pets,
  'music': Icons.music_note,
  'bag': Icons.shopping_bag,
  'art': Icons.brush,
  'nature': Icons.forest,
  'coffee': Icons.coffee,
  'water': Icons.water_drop,
  'energy': Icons.electric_bolt,
  'mobile': Icons.phone_android,
  'tech': Icons.laptop,
  'book': Icons.book,
  'child': Icons.child_care,
  'gift': Icons.card_giftcard,
  'groceries': Icons.local_grocery_store,
  'clothing': Icons.checkroom,
  'repair': Icons.build,
  'bills': Icons.pending_actions,
  'savings': Icons.savings,
  'salary': Icons.download,
  'entertainment': Icons.movie,
  'religious': Icons.church,
  'transport': Icons.train,
  'agriculture': Icons.agriculture,
  'realestate': Icons.real_estate_agent,
  'payments': Icons.payments,
  'investment': Icons.rocket_launch,
  'family': Icons.diversity_3,
  'celebration': Icons.celebration,
  'bank': Icons.account_balance,
};

/// Parse une chaîne hexadécimale en couleur. Retourne la couleur primaire en cas d'échec.
Color parseLedgerColor(String colorString) {
  try {
    return Color(int.parse(colorString));
  } catch (_) {
    return AppColors.primary;
  }
}
