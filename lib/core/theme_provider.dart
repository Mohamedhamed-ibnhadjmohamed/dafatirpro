import 'package:flutter/material.dart';
import 'session_manager.dart';

/// Provider qui gère le mode de thème (clair, sombre, système).
/// Persiste le choix via SessionManager et notifie les widgets lors du changement.
class ThemeProvider extends ChangeNotifier {
  final SessionManager _manager;
  ThemeProvider(this._manager);

  ThemeMode _mode = ThemeMode.light;

  /// Mode de thème courant (sombre par défaut).
  ThemeMode get mode => _mode;

  /// Charge le mode de thème sauvegardé depuis SessionManager.
  Future<void> load() async {
    final saved = _manager.themeMode;
    if (saved != null) {
      _mode = _themeModeFromString(saved);
      notifyListeners();
    }
  }

  /// Définit un nouveau mode de thème et le persiste.
  Future<void> setMode(ThemeMode mode) async {
    if (_mode == mode) return;
    _mode = mode;
    notifyListeners();
    await _manager.setThemeMode(_themeModeToString(mode));
  }

  /// Convertit une chaîne en ThemeMode ('light', 'dark', 'system' -> défaut).
  static ThemeMode _themeModeFromString(String s) {
    switch (s) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  /// Convertit un ThemeMode en chaîne pour la persistance.
  static String _themeModeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }
}
