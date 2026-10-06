# DafatirPro / دفاتر برو

Application de gestion financière personnelle **hors-ligne** avec système freemium Pro.
Suivez vos revenus et dépenses dans plusieurs cahiers, visualisez des statistiques, gérez des transactions récurrentes — le tout stocké localement sur votre appareil.

> 📖 **Changelog détaillé** → voir [`CHANGELOG.md`](./CHANGELOG.md) (cohérence modèles/DB/app)

---

## Fonctionnalités

- **Multi-cahiers** : créez des cahiers avec nom, description, couleur, icône et budget optionnel
- **Revenus & Dépenses** : enregistrez des écritures avec type (`EntryType` enum), montant, description, date, méthode de paiement
- **Écritures récurrentes** : planifiez des transactions quotidiennes, hebdomadaires, mensuelles ou annuelles avec notifications locales (Pro)
- **Budget & Suivi** : chaque cahier peut avoir un budget ; barres de progression visuelles (Pro)
- **Recherche & Filtres** : recherche plein texte, filtre par type (revenu/dépense)
- **Statistiques & Graphiques** : diagramme circulaire, histogramme, ratios, soldes — propulsé par `fl_chart`
- **Export PDF / CSV** : exportez les écritures d'un cahier en PDF ou CSV (Pro)
- **Import CSV** : importez des écritures depuis un fichier CSV (Pro)
- **Sauvegarde & Restauration** : sauvegardez la base SQLite complète, partagez-la, restaurez-la (Pro)
- **Multi-langue** : français (défaut), anglais, arabe (RTL)
- **Thème sombre/clair/système** : choix persistant, mode sombre par défaut
- **Devises** : TND (DT), EUR (€), USD ($)
- **Connexion locale** : authentification par **téléphone** + mot de passe avec hachage SHA-256 (sel = phone)
- **Vérification SMS simulée** : code à 6 chiffres avant création du compte
- **Système freemium Pro** : 3 cahiers / 50 écritures par cahier gratuits, illimité en Pro
- **Achat in-app** : débloquez Pro via l'App Store/Google Play ou code de réduction
- **Interface adaptative** : `NavigationBar` avec onglets Accueil, Cahiers, Analyses, Profil
- **Animations** : transitions de pages, onboarding animé, shimmer FAB, HapticFeedback
- **Gestion des erreurs** : ErrorBoundary, feedback helper (snackbars), retry sur les empty states

---

## Technologies

| Technologie | Version | Rôle |
|-------------|---------|------|
| Flutter | 3.x | Framework |
| Dart | 3.x | Langage |
| `sqflite` | ^2.4.2 | Base de données SQLite locale |
| `shared_preferences` | ^2.3.5 | Stockage persistant des préférences |
| `provider` | ^6.1.4 | Gestion d'état (ChangeNotifier) |
| `go_router` | ^14.8.1 | Routage déclaratif avec shell de navigation |
| `fl_chart` | ^0.70.2 | Graphiques (circulaire, barres) |
| `flutter_local_notifications` | ^18.0.1 | Notifications pour écritures récurrentes |
| `pdf` | ^3.11.2 | Génération de rapports PDF |
| `printing` | ^5.13.4 | Impression / aperçu PDF |
| `file_picker` | ^10.0.0 | Sélection de fichiers CSV |
| `share_plus` | ^10.1.4 | Partage de fichiers |
| `crypto` | ^3.0.7 | Hachage SHA-256 des mots de passe |
| `google_fonts` | ^8.1.0 | Typographie Inter |
| `flutter_slidable` | ^4.0.3 | Actions glissables sur les cartes |

---

## Architecture

```
lib/
├── main.dart                    # Point d'entrée, MultiProvider racine
├── core/                        # Configuration, providers, utilitaires
│   ├── router.dart              # GoRouter (ShellRoute + refreshListenable)
│   ├── session_manager.dart     # Gestionnaire de session (singleton)
│   ├── session_provider.dart    # Provider d'état de session
│   ├── theme_provider.dart      # Mode de thème (clair/sombre/système)
│   ├── locale_provider.dart     # Langue (fr/en/ar)
│   ├── currency_provider.dart   # Devise (TND/EUR/USD)
│   ├── pro_manager.dart         # État Pro (SharedPreferences)
│   ├── pro_provider.dart        # Provider Pro (ChangeNotifier)
│   ├── app_theme.dart           # Thèmes Material 3, design tokens (AppColors, AppRadius)
│   ├── responsive.dart          # Utilitaires responsive
│   ├── password_hasher.dart     # Hachage SHA-256 (sel applicatif fixe)
│   ├── feedback_helper.dart     # Snackbars succès/erreur
│   ├── ledger_helpers.dart      # Aide pour les couleurs/icônes de cahiers
│   └── error_boundary.dart      # Capture globale des erreurs Flutter
├── data/
│   ├── database/
│   │   ├── db_helper.dart       # Initialisation et migration SQLite (v9)
│   │   └── app_database.dart    # Constantes des noms de tables
│   ├── models/                  # User, Ledger, Entry (immutables, enums, copyWith)
│   ├── repositories/           # CRUD par entité
│   └── services/               # Notifications, sauvegarde, export
├── l10n/
│   └── app_localizations.dart   # 300+ chaînes en français, anglais, arabe
└── presentation/
    ├── screens/                 # Écrans (auth, ledger, stats, paramètres…)
    └── widgets/                 # Widgets réutilisables (shimmer FAB, empty state, user card…)
```

**Pattern** : Repository → Provider (ChangeNotifier) → Widget
**DI** : `MultiProvider` en racine (`main.dart`)
**Navigation** : GoRouter avec `ShellRoute` + `refreshListenable` pour les changements d'auth

---

## Installation

```bash
# Cloner le dépôt
git clone <url-du-depot>
cd dafatirpro

# Installer les dépendances
flutter pub get

# Lancer en mode développement
flutter run

# Construire l'APK de release
flutter build apk --release
```

**Configuration minimale** :
- Flutter SDK (dernière version stable)
- Android min SDK 21, compileSdk 36
- Kotlin (plugin Android intégré)

---

## Utilisation

### Premiers pas
1. Lancez l'application — écran d'accueil animé
2. Créez un compte (nom, email optionnel, mot de passe) ou connectez-vous
3. Terminez l'onboarding (5 pages : langue, pays, 3 slides)
4. Créez votre premier cahier depuis l'onglet **Cahiers**
5. Ajoutez des écritures
6. Explorez les statistiques et les paramètres
7. Toutes les fonctionnalités sont gratuites

---

## Build & Déploiement

```bash
# Analyser le code
flutter analyze

# Nettoyer
flutter clean

# Obtenir les dépendances
flutter pub get

# Build Android APK
flutter build apk --release
# Sortie : build/app/outputs/flutter-apk/app-release.apk

# Build Android App Bundle
flutter build appbundle --release
```

---

## Base de données

**Version** : 9 (migrations automatiques depuis v1)

| Table | Colonnes | Modèle Dart |
|-------|----------|-------------|
| `users` | `id`, `name`, `phone` (UNIQUE), `email`, `password`, `role`, `is_pro`, `created_at`, `avatar_url`, `last_login_at` | `User` avec `UserRole` enum |
| `ledgers` | `id`, `user_id`, `name`, `description`, `budget`, `color`, `icon`, `is_archived`, `created_at`, `updated_at` | `Ledger` (immutable, `copyWith`) |
| `entries` | `id`, `ledger_id`, `type`, `amount`, `description`, `category`, `date`, `is_recurring`, `frequency`, `updated_at`, `payment_method`, `is_archived` | `Entry` avec `EntryType` et `RecurrenceFrequency` enums |
| `redeem_codes` | `id`, `code` (UNIQUE), `value`, `used_by`, `created_by` | `RedeemCode` |

> Détail complet des colonnes, types et parsing → [`CHANGELOG.md`](./CHANGELOG.md#db-v9-actuelle)

---

## Pro / Freemium

| Fonctionnalité | Gratuit | Pro |
|----------------|---------|-----|
| Cahiers | 3 max | Illimité |
| Écritures par cahier | 50 max | Illimité |
| Export CSV/PDF | ✗ | ✓ |
| Import CSV | ✗ | ✓ |
| Sauvegarde/Restauration | ✗ | ✓ |
| Écritures récurrentes | ✗ | ✓ |
| Budget par cahier | ✗ | ✓ |

---

## Licence

Projet privé — tous droits réservés.
