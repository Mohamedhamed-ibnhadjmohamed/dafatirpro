import 'package:flutter/material.dart';
import 'session_manager.dart';

/// Provider qui gère la locale (langue) de l'application.
/// Persiste le choix via SessionManager et notifie les widgets lors du changement.
class LocaleProvider extends ChangeNotifier {
  final SessionManager _manager;
  LocaleProvider(this._manager);

  Locale _locale = const Locale('fr');
  /// Locale courante (français par défaut).
  Locale get locale => _locale;

  /// Charge la locale sauvegardée depuis SessionManager.
  Future<void> load() async {
    final saved = _manager.localeCode;
    if (saved != null) {
      _locale = Locale(saved);
      notifyListeners();
    }
  }

  /// Définit une nouvelle locale et la persiste.
  Future<void> setLocale(Locale locale) async {
    if (_locale == locale) return;
    _locale = locale;
    notifyListeners();
    await _manager.setLocaleCode(locale.languageCode);
  }
}
