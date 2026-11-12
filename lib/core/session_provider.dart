import 'package:flutter/material.dart';
import '../data/models/user.dart';
import 'session_manager.dart';

/// Provider qui expose l'état de la session aux widgets.
/// Wrapper autour de SessionManager avec notification des changements.
class SessionProvider extends ChangeNotifier {
  final SessionManager _manager;
  SessionProvider(this._manager);

  /// Vrai si l'utilisateur est connecté avec un vrai compte.
  bool get isLoggedIn => _manager.isLoggedIn;
  /// Vrai si l'application est utilisée en mode local, sans compte.
  bool get isGuest => _manager.isGuest;
  /// Vrai si l'utilisateur a accès à l'application (compte ou mode local).
  bool get hasActiveSession => _manager.hasActiveSession;
  /// Vrai si l'onboarding est terminé.
  bool get isOnboardingDone => _manager.isOnboardingDone;
  /// Identifiant du profil utilisé (compte ou profil local).
  int? get currentUserId => _manager.currentUserId;
  /// Vrai si l'utilisateur courant est administrateur.
  bool get isCurrentUserAdmin => _manager.isCurrentUserAdmin;

  /// Sauvegarde la session et notifie les widgets.
  Future<void> saveSession(User user) async {
    await _manager.saveSession(user);
    notifyListeners();
  }

  /// Démarre une session locale (sans compte) et notifie les widgets.
  Future<void> startGuestSession(int userId) async {
    await _manager.startGuestSession(userId);
    notifyListeners();
  }

  /// Met à jour les informations du profil utilisateur et notifie les widgets.
  Future<void> updateUserInfo({String? name, String? phone, String? email, UserRole? role, bool? isPro}) async {
    await _manager.updateSessionUser(name: name, phone: phone, email: email, role: role, isPro: isPro);
    notifyListeners();
  }

  /// Supprime la session et notifie les widgets.
  Future<void> clearSession() async {
    await _manager.clearSession();
    notifyListeners();
    // Déclenche le refreshListenable du GoRouter après que les widgets
    // ont été notifiés et ont relu hasActiveSession = false
    _manager.sessionNotifier.value = false;
  }

  /// Marque l'onboarding comme terminé et notifie les widgets.
  Future<void> setOnboardingDone() async {
    await _manager.setOnboardingDone();
    notifyListeners();
  }
}
