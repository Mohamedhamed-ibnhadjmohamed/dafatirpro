import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models/user.dart';

/// Gestionnaire de session persistant via SharedPreferences.
/// Singleton : stocke et récupère les données utilisateur, les préférences
/// (thème, locale, devise) et l'état de l'application.
class SessionManager {
  static const _keyUserId = 'user_id';
  static const _keyUserName = 'user_name';
  static const _keyUserPhone = 'user_phone';
  static const _keyUserEmail = 'user_email';
  static const _keyThemeMode = 'theme_mode';
  static const _keyOnboarding = 'onboarding_done';
  static const _keyLocale = 'locale';
  static const _keyCurrency = 'currency';
  static const _keyUserRole = 'user_role';
  static const _keyUserPro = 'is_pro';
  static const _keyCountryCode = 'country_code';
  static const _keyGuestMode = 'guest_mode';
  static const _keyGuestUserId = 'guest_user_id';

  /// Instance singleton unique.
  static final SessionManager instance = SessionManager._();
  SessionManager._();

  /// Notifie les changements d'accès (connexion, mode local, déconnexion).
  /// Utilisé par le refreshListenable du GoRouter.
  final sessionNotifier = ValueNotifier<bool>(false);

  SharedPreferences? _prefs;

  /// Initialise SharedPreferences.
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    sessionNotifier.value = hasActiveSession;
  }

  /// Vrai si un vrai compte utilisateur est connecté (userId > 0).
  bool get isLoggedIn {
    if (isGuest) return false;
    final id = _prefs?.getInt(_keyUserId);
    return id != null && id > 0;
  }

  /// Vrai si l'application est utilisée en mode local, sans compte.
  bool get isGuest {
    if (_prefs?.getBool(_keyGuestMode) != true) return false;
    final id = _prefs?.getInt(_keyGuestUserId);
    return id != null && id > 0;
  }

  /// Vrai si l'utilisateur a accès à l'application (compte ou mode local).
  bool get hasActiveSession => isLoggedIn || isGuest;

  /// Vrai si l'onboarding a été complété.
  bool get isOnboardingDone => _prefs?.getBool(_keyOnboarding) ?? false;

  /// Identifiant du profil utilisé (utilisateur connecté ou profil local).
  int? get currentUserId =>
      isGuest ? _prefs?.getInt(_keyGuestUserId) : _prefs?.getInt(_keyUserId);

  /// Code de la locale sauvegardée (ex: 'fr', 'en').
  String? get localeCode => _prefs?.getString(_keyLocale);

  /// Sauvegarde le code de la locale.
  Future<void> setLocaleCode(String code) async {
    await _prefs!.setString(_keyLocale, code);
  }

  /// Code de la devise sauvegardée.
  String? get currencyCode => _prefs?.getString(_keyCurrency);

  /// Sauvegarde le code de la devise.
  Future<void> setCurrencyCode(String code) async {
    await _prefs!.setString(_keyCurrency, code);
  }

  /// Code du pays sauvegardé (ISO 3166-1 alpha-2).
  String? get countryCode => _prefs?.getString(_keyCountryCode);

  /// Sauvegarde le code du pays.
  Future<void> setCountryCode(String code) async {
    await _prefs!.setString(_keyCountryCode, code);
  }

  /// Retourne l'objet User reconstruit à partir des données sauvegardées.
  /// Retourne null en mode local (aucun compte).
  User? get user {
    if (isGuest) return null;
    final id = _prefs?.getInt(_keyUserId);
    if (id == null || id <= 0) return null;
    return User(
      id: id,
      name: _prefs!.getString(_keyUserName) ?? '',
      phone: _prefs!.getString(_keyUserPhone) ?? '',
      email: _prefs!.getString(_keyUserEmail),
      password: '',
      createdAt: DateTime.now(),
      role: UserRole.values.firstWhere(
        (r) => r.name == _prefs!.getString(_keyUserRole),
        orElse: () => UserRole.user,
      ),
      isPro: _prefs!.getBool(_keyUserPro) ?? false,
    );
  }

  /// Vrai si l'utilisateur courant a le rôle 'admin'.
  bool get isCurrentUserAdmin {
    if (isGuest) return false;
    final role = _prefs?.getString(_keyUserRole);
    if (role == null) return false;
    return UserRole.values.firstWhere(
      (r) => r.name == role,
      orElse: () => UserRole.user,
    ) == UserRole.admin;
  }

  /// Vrai si l'utilisateur courant est Pro.
  bool get isPro => !isGuest && (_prefs?.getBool(_keyUserPro) ?? false);

  /// Définit le statut Pro de l'utilisateur courant.
  Future<void> setProStatus(bool value) async {
    await _prefs!.setBool(_keyUserPro, value);
  }

  /// Sauvegarde les informations de la session après connexion.
  Future<void> saveSession(User user) async {
    // Un compte réel remplace toujours un éventuel mode local.
    await _prefs!.remove(_keyGuestMode);
    await _prefs!.remove(_keyGuestUserId);
    await _prefs!.setInt(_keyUserId, user.id ?? 0);
    await _prefs!.setString(_keyUserName, user.name);
    if (user.phone != null) await _prefs!.setString(_keyUserPhone, user.phone!);
    if (user.email != null) await _prefs!.setString(_keyUserEmail, user.email!);
    await _prefs!.setString(_keyUserRole, user.role.name);
    await _prefs!.setBool(_keyUserPro, user.isPro);
    sessionNotifier.value = true;
  }

  /// Démarre une session locale sans compte rattachée au profil local [userId].
  Future<void> startGuestSession(int userId) async {
    // On efface toute trace d'un ancien compte : le mode local est anonyme.
    await _prefs!.remove(_keyUserId);
    await _prefs!.remove(_keyUserName);
    await _prefs!.remove(_keyUserPhone);
    await _prefs!.remove(_keyUserEmail);
    await _prefs!.remove(_keyUserRole);
    await _prefs!.remove(_keyUserPro);
    await _prefs!.setBool(_keyGuestMode, true);
    await _prefs!.setInt(_keyGuestUserId, userId);
    sessionNotifier.value = true;
  }

  /// Met à jour l'identifiant du profil local (après restauration de données).
  Future<void> updateGuestUserId(int userId) async {
    await _prefs!.setInt(_keyGuestUserId, userId);
  }

  Future<void> updateSessionUser({String? name, String? phone, String? email, UserRole? role, bool? isPro}) async {
    if (name != null) await _prefs!.setString(_keyUserName, name);
    if (phone != null) await _prefs!.setString(_keyUserPhone, phone);
    if (email != null) await _prefs!.setString(_keyUserEmail, email);
    if (role != null) await _prefs!.setString(_keyUserRole, role.name);
    if (isPro != null) await _prefs!.setBool(_keyUserPro, isPro);
  }

  /// Supprime les données de session (déconnexion ou sortie du mode local).
  Future<void> clearSession() async {
    await _prefs!.remove(_keyUserId);
    await _prefs!.remove(_keyUserName);
    await _prefs!.remove(_keyUserPhone);
    await _prefs!.remove(_keyUserEmail);
    await _prefs!.remove(_keyUserRole);
    await _prefs!.remove(_keyUserPro);
    await _prefs!.remove(_keyGuestMode);
    await _prefs!.remove(_keyGuestUserId);
    // Le notifier de navigation est mis à jour par SessionProvider.
  }

  /// Marque l'onboarding comme terminé.
  Future<void> setOnboardingDone() async {
    await _prefs!.setBool(_keyOnboarding, true);
  }

  /// Mode de thème sauvegardé ('light', 'dark', 'system').
  String? get themeMode => _prefs?.getString(_keyThemeMode);

  /// Sauvegarde le mode de thème.
  Future<void> setThemeMode(String mode) async {
    await _prefs!.setString(_keyThemeMode, mode);
  }
}
