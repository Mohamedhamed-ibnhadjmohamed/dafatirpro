import 'package:flutter/material.dart';
import 'app_theme.dart';

/// Correspondance entre les clés d'icônes (string) et les icônes Material Design.
/// Utilisé pour associer une icône personnalisée à chaque cahier.
const Map<String, IconData> ledgerIconMap = {
  'wallet': Icons.account_balance_wallet_outlined,
  'shopping': Icons.shopping_cart_outlined,
  'home': Icons.home_outlined,
  'car': Icons.directions_car_outlined,
  'food': Icons.restaurant_outlined,
  'travel': Icons.flight_outlined,
  'school': Icons.school_outlined,
  'health': Icons.medical_services_outlined,
  'games': Icons.sports_esports_outlined,
  'work': Icons.work_outline,
  'fitness': Icons.fitness_center_outlined,
  'pets': Icons.pets_outlined,
  'music': Icons.music_note_outlined,
  'bag': Icons.shopping_bag_outlined,
  'art': Icons.brush_outlined,
  'nature': Icons.forest_outlined,
  'coffee': Icons.coffee_outlined,
  'water': Icons.water_drop_outlined,
  'energy': Icons.electric_bolt_outlined,
  'mobile': Icons.phone_android_outlined,
  'tech': Icons.laptop_outlined,
  'book': Icons.book_outlined,
  'child': Icons.child_care_outlined,
  'gift': Icons.card_giftcard_outlined,
  'groceries': Icons.local_grocery_store_outlined,
  'clothing': Icons.checkroom_outlined,
  'repair': Icons.build_outlined,
  'bills': Icons.pending_actions_outlined,
  'savings': Icons.savings_outlined,
  'salary': Icons.download_outlined,
  'entertainment': Icons.movie_outlined,
  'religious': Icons.church_outlined,
  'transport': Icons.train_outlined,
  'agriculture': Icons.agriculture_outlined,
  'realestate': Icons.real_estate_agent_outlined,
  'payments': Icons.payments_outlined,
  'investment': Icons.rocket_launch_outlined,
  'family': Icons.diversity_3_outlined,
  'celebration': Icons.celebration_outlined,
  'bank': Icons.account_balance_outlined,
};

/// Parse une chaîne hexadécimale en couleur. Retourne la couleur primaire en cas d'échec.
Color parseLedgerColor(String colorString) {
  try {
    return Color(int.parse(colorString));
  } catch (_) {
    return AppColors.primary;
  }
}
