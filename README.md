# DafatirPro / دفاتر برو

Application de gestion financière personnelle **hors-ligne** pour Android, iOS et macOS.
Suivez vos revenus et dépenses dans plusieurs cahiers, visualisez vos statistiques, gérez
vos écritures récurrentes et exportez vos données — le tout stocké localement sur votre appareil.

> 📖 **Documentation technique détaillée** → voir [`CHANGELOG.md`](./CHANGELOG.md)
> (schéma SQLite, mapping modèles/DB, règles de cohérence, historique des migrations)

---

## Sommaire

- [Aperçu](#aperçu)
- [Fonctionnalités](#fonctionnalités)
- [Technologies](#technologies)
- [Architecture](#architecture)
- [Prérequis](#prérequis)
- [Installation](#installation)
- [Lancement et build](#lancement-et-build)
- [Utilisation](#utilisation)
- [Navigation](#navigation)
- [Base de données](#base-de-données)
- [Services](#services)
- [Thème et design](#thème-et-design)
- [Internationalisation](#internationalisation)
- [Devises et pays](#devises-et-pays)
- [Tests](#tests)
- [Dépannage](#dépannage)
- [Conventions de développement](#conventions-de-développement)
- [Licence](#licence)

---

## Aperçu

DafatirPro (version `1.0.0+1`) est une application Flutter locale qui fonctionne
sans serveur ni compte en ligne (plusieurs comptes peuvent être créés sur le même appareil) :

- **Stockage local** : base SQLite (`dafatir.db`) + préférences dans `SharedPreferences`.
- **Aucune API distante** : les données financières ne quittent jamais l'appareil.
- **Toutes les fonctionnalités sont gratuites et débloquées** (pas de limite de cahiers
  ni d'écritures, pas d'achat in-app).
- **Multi-langue** : français (défaut), anglais et arabe (interface RTL).
- **Thème** : clair (défaut), sombre ou système, avec une palette chaude « carnet comptable ».

---

## Fonctionnalités

### Comptes et session

- **Inscription locale** : nom, email optionnel, mot de passe (6 caractères minimum) et confirmation.
- **Connexion** par identifiant : le nom, le téléphone ou l'email fonctionnent indifféremment.
- **Mot de passe haché en SHA-256** avec un sel applicatif fixe (`dafatir_salt_2024`).
- **Session persistante** via `SharedPreferences` (déconnexion et suppression de compte disponibles).
- **Modification du profil** (nom, email) et **changement de mot de passe**.
- **Suppression de compte** avec effacement en cascade des cahiers, écritures et codes.
- **Mode local (invité)** : utilisation sans compte via « Continuer sans compte » ; un profil
  local est créé et les données restent sur l'appareil.

> Le champ `phone` reste présent en base pour la compatibilité et peut servir d'identifiant,
> mais il n'est plus demandé à l'inscription. L'ancienne vérification SMS n'existe plus.

### Cahiers

- Création, modification et suppression d'un cahier avec **nom, description, couleur, icône**
  (46 icônes Material) et **budget optionnel**.
- Liste des cahiers avec solde, total des dépenses et **barre de progression du budget**.
- Écran de détail par cahier : solde, revenus, dépenses, recherche et filtres.

### Écritures

- **Revenus et dépenses** : montant, description, date et catégorie.
- **catégories** prédéfinies : alimentation, transport, études, santé, loisirs, abonnements.
- **Recherche plein texte** sur la description et **filtres** par type et par catégorie.
- **Écritures récurrentes** : fréquence quotidienne, hebdomadaire, mensuelle ou annuelle,
  avec **notification locale** planifiée et écran dédié listant la prochaine échéance.
- Actions rapides sur les cartes (glissement) : modifier, supprimer.

> **Limitation connue** : avec `flutter_local_notifications` 18.0.1,
> `periodicallyShow` ne propose que des intervalles quotidiens et hebdomadaires.
> Les rappels des écritures mensuelles et annuelles sont donc émis chaque semaine ;
> la fréquence enregistrée sur l'écriture reste correcte.

### Tableau de bord

- Solde global, total des revenus et des dépenses.
- Cartes de cahiers avec animation *staggered* et transition `Hero`.
- **5 dernières écritures** toutes catégories confondues.
- États vides illustrés avec actions de reprise.

### Analyses

- Carte de synthèse : solde net, revenus, dépenses.
- Barre de progression revenus / dépenses.
- **Diagramme circulaire** revenus vs dépenses.
- **Histogramme des flux** (revenus/dépenses) sur les 5 derniers mois.
- **Diagramme circulaire par catégorie** de dépenses.
- **Fiches statistiques** détaillées par cahier.


### Interface

- Material 3 avec une barre basse à 4 onglets sur téléphone et un rail latéral cohérent
  sur tablette/desktop.
- Direction « carnet comptable chaleureux » : papier ivoire, filets de carnet, titres serif
  (Fraunces), texte lisible (Manrope), terracotta/forêt/ocre/brique.
- Animations discrètes (transitions de pages, révélation du démarrage), `HapticFeedback`
  et retours visuels tactiles de 48–52 px.
- `EmptyState` réutilisable, dialogues de confirmation, snackbars de succès/erreur.
- Routes secondaires en plein écran (formulaires, détail, paramètres, sélecteurs) sans
  doubler la navigation.
- `ErrorBoundary` pour capturer les erreurs de rendu.

---

## Technologies

| Technologie | Version | Rôle |
|-------------|---------|------|
| Flutter | 3.x (stable) | Framework UI |
| Dart | `^3.12.0` | Langage |
| `flutter_localizations` / `intl` | SDK / `any` | Localisation Material et formats |
| `sqflite` | ^2.4.2+1 | Base de données SQLite locale |
| `path` | ^1.9.0 | Manipulation des chemins de fichiers |
| `path_provider` | ^2.1.5 | Répertoires de l'application |
| `shared_preferences` | ^2.3.5 | Persistance de la session et des préférences |
| `provider` | ^6.1.4 | Gestion d'état (`ChangeNotifier`) |
| `go_router` | ^14.8.1 | Routage déclaratif avec `ShellRoute` |
| `fl_chart` | ^0.70.2 | Graphiques (camembert, barres) |
| `flutter_local_notifications` | ^18.0.1 | Notifications des écritures récurrentes |
| `pdf` | ^3.11.2 | Génération des rapports PDF |
| `printing` | ^5.13.4 | Dépendance déclarée (le partage PDF passe actuellement par `share_plus`) |
| `file_picker` | ^10.0.0 | Sélection des fichiers CSV |
| `share_plus` | ^10.1.4 | Partage de fichiers via le système |
| `crypto` | ^3.0.7 | Hachage SHA-256 des mots de passe |
| `flutter_slidable` | ^4.0.3 | Actions glissables sur les écritures |
| `cupertino_icons` | ^1.0.8 | Icônes Cupertino |

**Dev / outils** : `flutter_test`, `flutter_lints` ^6.0.0, `flutter_launcher_icons` ^0.14.3
(génération des icônes depuis `assets/logo.png`).

---

## Architecture

```
lib/
├── main.dart                      # Point d'entrée, MultiProvider, MaterialApp.router
├── core/                          # Configuration, état global, utilitaires
│   ├── app_spacing.dart           # Constantes d'espacement
│   ├── app_theme.dart             # Thèmes Material 3, AppColors, AppRadius
│   ├── country_provider.dart      # Pays sélectionné
│   ├── currency_provider.dart     # Devise sélectionnée (162 devises)
│   ├── data/countries.dart        # Référentiel de 198 pays
│   ├── entry_categories.dart      # Catégories d'écritures (icône, couleur, libellés)
│   ├── formatters.dart           # Formatage compact des montants (milliers, décimale, signe)
│   ├── exceptions.dart            # Hiérarchie AppException
│   ├── feedback_helper.dart       # Snackbars succès / erreur
│   ├── helpers/country_helper.dart# Drapeaux, devises, recherche pays
│   ├── ledger_helpers.dart        # Icônes et couleurs des cahiers
│   ├── locale_provider.dart       # Langue (fr/en/ar)
│   ├── logger_service.dart        # Journalisation centralisée (dart:developer)
│   ├── password_hasher.dart       # SHA-256 + sel applicatif fixe
│   ├── pro_manager.dart           # Conservé pour compatibilité (tout est gratuit)
│   ├── pro_provider.dart          # Ditto — aucune limitation appliquée
│   ├── responsive.dart            # Helpers mobile / tablette / desktop
│   ├── result.dart                # Type Result (succès / échec)
│   ├── router.dart                # GoRouter + ShellRoute + redirections
│   ├── services/
│   │   ├── country_service.dart   # Recherche de pays
│   │   └── currency_service.dart  # Recherche de devises (taux : non implémenté)
│   ├── session_manager.dart       # Persistance de session et préférences (singleton)
│   ├── session_provider.dart      # Provider d'état de session
│   ├── staggered_animation.dart   # Animation d'apparition en cascade
│   └── theme_provider.dart        # Mode de thème persistant
├── data/
│   ├── database/
│   │   ├── app_database.dart      # Noms de tables et de la base
│   │   └── db_helper.dart         # Création, ouverture, migrations (v9)
│   ├── models/                    # User, Ledger, Entry + modèles pays/devise/paramètres
│   ├── repositories/
│   │   ├── entry_repository.dart  # CRUD + agrégats (soldes, catégories, récurrences)
│   │   ├── ledger_repository.dart # CRUD des cahiers
│   │   └── user_repository.dart   # Auth, profil, mot de passe, suppression
│   └── services/
│       ├── backup_helper.dart     # UI de sauvegarde / restauration
│       ├── backup_service.dart    # Copie et remplacement du fichier SQLite
│       ├── export_service.dart    # Export CSV/PDF, import CSV
│       └── notification_service.dart # Notifications locales récurrentes
├── l10n/
│   └── app_localizations.dart     # 304 clés × 3 langues (fr/en/ar)
└── presentation/
    ├── screens/                   # 16 écrans (auth, dashboard, cahiers, analyses…)
    └── widgets/                   # 10 fichiers de widgets réutilisables
```

### Principes

- **Couches** : `presentation` → `data/repositories` → `data/database` ; `core` fournit
  l'état global, les providers et les utilitaires.
- **Accès aux données** : les repositories encapsulent tout le SQL. Les écrans métier
  (dashboard, cahiers, analyses) les interrogent directement ; les providers
  `ChangeNotifier` gèrent l'état transversal (session, thème, langue, devise, pays).
- **Injection de dépendances** : `MultiProvider` à la racine dans `main.dart`.
- **Navigation** : un seul `GoRouter` avec `ShellRoute` et `refreshListenable`
  (`SessionManager.isLoggedInNotifier`) pour réagir aux connexions/déconnexions.
- **Erreurs** : exceptions typées (`DatabaseException`, `AuthException`, `ExportException`,
  `BackupException`, `NotificationException`…), journalisées via `LoggerService`, puis
  remontées à l'utilisateur par `feedback_helper.dart`.

### Points d'attention

- `ProManager` / `ProProvider` sont conservés uniquement pour la compatibilité des tests :
  toutes les méthodes retournent `true` et les limites valent `999999`.
- La table `redeem_codes` et les clés de traduction « Pro / SMS » sont héritées d'anciennes
  versions ; aucun écran ne les utilise aujourd'hui.
- `CurrencyService.getExchangeRate` retourne `1.0` : la conversion de devises n'est pas
  implémentée (aucune API de taux de change).

---

## Prérequis

- **Flutter SDK stable** récent (Dart `>= 3.12.0`, contrainte du `pubspec.yaml`).
- **Android** : `compileSdk 36`, Java 17, *core library desugaring* activé. Le `minSdk`
  suit la valeur par défaut de Flutter (`flutter.minSdkVersion`).
- **iOS / macOS** : Xcode et CocoaPods à jour.
- Un appareil ou émulateur Android/iOS (ou macOS).

> Cibles : Android, iOS et macOS. Les dossiers `web/`, `linux/` et `windows/` sont générés
> par Flutter, mais `sqflite` n'est pas pris en charge sur le Web et ces cibles ne sont pas
> configurées/testées pour l'application.

---

## Installation

```bash
# 1. Cloner le dépôt
git clone <url-du-depot>
cd dafatirpro

# 2. Installer les dépendances
flutter pub get

# 3. Vérifier l'environnement Flutter
flutter doctor

# 4. Lancer l'application
flutter run
```

### Icônes de l'application (optionnel)

```bash
dart run flutter_launcher_icons
```

La configuration se trouve dans `pubspec.yaml` (`flutter_launcher_icons`) et utilise
`assets/logo.png`. Le script `generate_logo.py` permet de régénérer les variantes du logo.

---

## Lancement et build

```bash
# Analyse statique
flutter analyze

# Tests
flutter test

# Nettoyage complet
flutter clean
flutter pub get

# Android — APK de release
flutter build apk --release
# Sortie : build/app/outputs/flutter-apk/app-release.apk

# Android — App Bundle (Play Store)
flutter build appbundle --release

# iOS — archive (macOS uniquement)
flutter build ipa --release

# macOS
flutter build macos --release
```

> La configuration Android de release utilise actuellement la signature `debug`
> (`android/app/build.gradle.kts`). Configurez un keystore avant toute publication.

---

## Utilisation

### Premiers pas

1. Lancez l'application : écran de démarrage animé (3 secondes).
2. Suivez l'onboarding en **5 étapes** : 3 diapositives de présentation, choix de la langue,
   puis choix du pays.
3. Créez un compte (nom, email optionnel, mot de passe) ou connectez-vous.
4. Créez votre premier cahier depuis l'onglet **Cahiers** (bouton flottant).
5. Ouvrez le cahier et ajoutez vos revenus/dépenses.
6. Définissez éventuellement un budget pour suivre sa progression.
7. Consultez l'onglet **Analyses** pour les graphiques et les soldes.
8. Personnalisez thème, langue, devise et pays depuis **Paramètres**.

### Identifiants de connexion

- À l'inscription, seul le **nom** est obligatoire ; l'email est optionnel.
- À la connexion, saisissez le **nom**, le **téléphone** ou l'**email** utilisé lors de
  l'inscription, puis le mot de passe.
- Un numéro interne unique est généré automatiquement si aucun téléphone n'est fourni.
- Les mots de passe sont stockés hachés (jamais en clair).

---

## Navigation

Routes déclarées dans `lib/core/router.dart` :

| Route | Écran | Accès |
|-------|-------|-------|
| `/splash` | `SplashScreen` | Public |
| `/onboarding` | `OnboardingScreen` | Public (obligatoire au premier lancement) |
| `/login` | `LoginScreen` | Public |
| `/register` | `RegisterScreen` | Public |
| `/home` | `DashboardScreen` | Connecté |
| `/ledgers` | `LedgersScreen` | Connecté |
| `/statistics` | `AnalyticsScreen` | Connecté |
| `/profile` | `ProfileScreen` | Connecté |
| `/settings` | `SettingsScreen` | Connecté |
| `/recurring-entries` | `RecurringEntriesScreen` | Connecté |
| `/ledger-detail` | `LedgerDetailScreen` | Connecté — `extra: Ledger` |
| `/add-entry` | `AddEntryScreen` | Connecté — `extra: {ledgerId, entry?}` |
| `/add-ledger` | `AddLedgerScreen` | Connecté — `extra: {ledger?}` |
| `/country-picker` | `CountryPickerScreen` | Connecté |
| `/currency-picker` | `CurrencyPickerScreen` | Connecté |

**Règles de redirection**

1. `/splash` est toujours autorisé.
2. Tant que l'onboarding n'est pas terminé, toute autre route redirige vers `/onboarding`.
3. Un utilisateur connecté ne peut pas ouvrir `/login` ou `/register` (redirection vers `/home`).
4. Les routes protégées redirigent vers `/login` si la session est absente.

Les routes `/settings`, `/recurring-entries`, `/ledger-detail`, `/add-entry`, `/add-ledger`,
`/country-picker` et `/currency-picker` utilisent une transition **slide + fade**.

---

## Base de données

- **Fichier** : `dafatir.db` (répertoire `getDatabasesPath()`).
- **Version du schéma** : **9**, avec migrations automatiques depuis la v1.
- **Clés étrangères** activées à l'ouverture (`PRAGMA foreign_keys = ON`).

### Tables

| Table | Colonnes | Modèle Dart |
|-------|----------|-------------|
| `users` | `id` (PK), `name`, `phone` (nullable), `email`, `password`, `created_at`, `role`, `is_pro`, `country_code`, `currency_code`, `avatar_url`, `last_login_at` | `User` (+ `UserRole`) |
| `ledgers` | `id` (PK), `user_id` (FK), `name`, `description`, `color`, `icon`, `created_at`, `budget`, `is_archived`, `updated_at` | `Ledger` (immutable, `copyWith`) |
| `entries` | `id` (PK), `ledger_id` (FK), `type`, `amount`, `description`, `category`, `date`, `is_recurring`, `frequency`, `updated_at`, `payment_method`, `is_archived` | `Entry` (+ `EntryType`, `RecurrenceFrequency`) |
| `redeem_codes` | `id` (PK), `code` (UNIQUE), `value`, `used_by` (FK), `created_by` (FK), `created_at` | Héritage — plus utilisé par l'UI |

**Conventions de stockage**

- Booléens : `INTEGER` `0` / `1`.
- Dates : `entries.date` au format `yyyy-MM-dd` ; les autres dates en ISO 8601 (`TEXT`).
- Enums : stockés via `.name` (`income` / `expense`, `daily` / `weekly` / `monthly` / `yearly`,
  `user` / `admin`).
- Couleurs : code hexadécimal (`#RRGGBB`), icônes : clé Material (`book`, `wallet`…).

### Migrations

| Version | Changements |
|---------|-------------|
| v1 | Tables `users`, `ledgers`, `entries` |
| v2 | `ledgers.budget`, `entries.is_recurring`, `entries.frequency` |
| v3 | `users.role` |
| v4 | Table `redeem_codes` |
| v5 | `users.is_pro` |
| v6 | `entries.category` |
| v7 | `users.country_code`, `users.currency_code` |
| v8 | `users.phone` (+ backfill et index unique) |
| v9 | `users.avatar_url`, `users.last_login_at`, `ledgers.is_archived`, `ledgers.updated_at`, `entries.updated_at`, `entries.payment_method`, `entries.is_archived` |

> Détail colonne par colonne, types et parsing → [`CHANGELOG.md`](./CHANGELOG.md#db-v9-actuelle).

---

## Services

### Notifications (`notification_service.dart`)

- Initialisation au démarrage, canal Android `recurring_entries`.
- Planification périodique selon `RecurrenceFrequency` (quotidien, hebdomadaire, mensuel,
  annuel) via `flutter_local_notifications`.
- `syncRecurringEntries()` replanifie les notifications au lancement.
- Annulation à la suppression/désactivation d'une récurrence, et à la déconnexion.

### Export (`export_service.dart`)

**CSV** — en-tête généré :

```csv
Type,Montant,Description,Date,Récurrent,Fréquence
expense,42.50,Courses,2026-10-22,Non,
income,1200.00,Salaire,2026-10-01,Oui,monthly
```

- `Type` : `income` ou `expense`.
- `Montant` : nombre décimal avec `.` (`42.50`).
- `Date` : `yyyy-MM-dd`.
- `Récurrent` : `Oui` ou `Non`.
- `Fréquence` : `daily`, `weekly`, `monthly`, `yearly` (ou vide).
- Les champs contenant `,`, `"` ou un saut de ligne sont échappés entre guillemets.
- L'import ignore la première ligne (en-tête) et les montants `<= 0`.

**PDF** — document A4 contenant : nom/description du cahier, résumé (solde, revenus,
dépenses, budget), puis tableau des écritures (date, type, montant, description).

### Sauvegarde (`backup_service.dart`)

- **Export** : ferme la base, copie `dafatir.db` dans
  `<documents>/dafatirpro_backups/dafatirpro_backup_<date>.db`, puis ouvre la feuille de partage.
- **Restauration** : liste les sauvegardes locales, remplace la base courante par celle
  sélectionnée. **Redémarrez l'application** après une restauration pour recharger
  la session et les données.

---

## Thème et design

- **Direction visuelle** : carnet comptable chaleureux, matérialisé par la maquette
  `design/preview.html`.
- **Material 3** (`useMaterial3: true`) avec `ColorScheme.fromSeed` recoloré à partir
  de la palette sémantique `AppPalette` (extension de thème accessible via `context.palette`).
- **Couleurs** : ivoire `#F7F1E6`, encre `#241F18`, terracotta `#B4502A`, forêt `#2E6B4F`,
  brique `#B04434`, ocre `#B07C22`. Le mode sombre conserve des bruns chauds, sans bleu froid.
  `AppColors` et `AppRadius` restent disponibles pour le code historique.
- **Rayons** (`AppRadius`) : `sm = 10`, `md = 16`, `lg = 20`, `xl = 26`.
- **Typographie** : Fraunces pour les titres et montants, Manrope pour le texte et les labels.
  Les TTF variables et leurs licences OFL sont embarqués dans `assets/fonts/` (aucun
  téléchargement à l'exécution).
- **Mode par défaut** : clair ; choix clair/sombre/système persisté dans `SharedPreferences`.
- **Composants partagés** : `PageHeader`, `CarnetCard`, `CarnetGroup`, `CarnetMenuRow`,
  `IconBadge`, `StatusPill`, `QuickActionTile`, `InitialsAvatar`, `BrandMark`, `ProBadge`
  (`lib/presentation/widgets/carnet_ui.dart`).
- **Responsive** : helpers `isTablet`, `isDesktop`, `responsivePadding`
  (`lib/core/responsive.dart`).

---

## Internationalisation

- Fichier unique : `lib/l10n/app_localizations.dart` (304 clés × 3 langues).
- Langues : `fr` (défaut), `en`, `ar` — l'arabe active automatiquement le sens **RTL**
  (`isRtl`).
- Aucun fichier ARB / `gen_l10n` : les traductions sont des `Map<String, String>` internes.
- Locale configurée dans `main.dart` avec `GlobalMaterialLocalizations`,
  `GlobalWidgetsLocalizations` et `GlobalCupertinoLocalizations`.
- Le choix de langue est persisté et modifiable depuis l'onboarding ou les paramètres.

**Ajouter une chaîne** :

1. Ajouter un getter dans `AppLocalizations` avec les trois traductions.
2. L'utiliser via `AppLocalizations.of(context).maCle`.
3. Vérifier `flutter analyze` et tester les trois langues (dont le RTL).

---

## Devises et pays

- **162 devises** prises en charge (`CurrencyProvider`), avec symbole et libellé.
  Valeur par défaut : **TND (DT)**.
- **198 pays** (`CountryData`) avec code ISO, nom localisé, devise associée et indicatif
  téléphonique. Valeur par défaut : **TN**.
- Sélecteurs dédiés : `/currency-picker` et `/country-picker` (recherche incluse).
- Les taux de change ne sont pas implémentés (`getExchangeRate` retourne `1.0`).

---

## Tests

```bash
# Tous les tests
flutter test

# Un fichier précis
flutter test test/models/entry_test.dart

# Avec couverture
flutter test --coverage
```

Suites existantes :

| Fichier | Contenu |
|---------|---------|
| `test/core/password_hasher_test.dart` | Hachage et vérification SHA-256 |
| `test/core/pro_manager_test.dart` | Compatibilité du manager « Pro » |
| `test/core/entry_categories_test.dart` | Catégories et libellés |
| `test/core/formatters_test.dart` | Formatage des montants (milliers, décimale, signe) |
| `test/models/entry_test.dart` | Sérialisation, enums, `copyWith` |
| `test/models/user_test.dart` | Mapping `User` ↔ DB |
| `test/presentation/widgets/app_filter_chip_test.dart` | Widget filtre |
| `test/presentation/widgets/empty_state_test.dart` | Widget état vide |
| `test/presentation/widgets/entry_card_test.dart` | Carte d'écriture |
| `test/presentation/widgets/menu_tile_test.dart` | Tuile de menu |
| `test/widget_test.dart` | Test de fumée (placeholder) |

> Aucun test n'ouvre actuellement de base SQLite. Pour tester les repositories sur la
> machine hôte, ajoutez `sqflite_common_ffi` en dépendance de développement et initialisez
> `databaseFactoryFfi` dans `setUpAll`.

---

## Dépannage

| Problème | Solution |
|----------|----------|
| Dépendances incohérentes | `flutter clean` puis `flutter pub get` |
| Erreur de génération Android | Vérifier Java 17 et `compileSdk 36` ; accepter les licences Android |
| Écran blanc / base inaccessible | Vérifier les logs (`LoggerService`) ; réinstaller ou restaurer une sauvegarde |
| Notifications absentes (Android 13+) | Autoriser les notifications dans les réglages système |
| Import CSV sans effet | Le fichier doit contenir un en-tête et au moins une ligne valide, montant `> 0` |
| Restauration sans effet immédiat | Redémarrer l'application pour recharger la base restaurée |
| Police arabe ou serif inattendue | Fraunces et Manrope n'embarquent pas tous les glyphes arabes : le rendu se rabat sur Noto Naskh/Noto Sans Arabic du système |
| Application non fonctionnelle sur Web/Linux/Windows | `sqflite` n'est pas disponible ; cibles supportées : Android, iOS, macOS |
| Icônes d'application obsolètes | `dart run flutter_launcher_icons` |

---

## Conventions de développement

- **Langue** : commentaires, libellés et documentation en français.
- **Cohérence modèles / DB / app** : toute modification d'un modèle (`lib/data/models/`)
  ou du schéma SQLite (`lib/data/database/db_helper.dart`) **doit** être répercutée dans
  [`CHANGELOG.md`](./CHANGELOG.md), avec la version de migration correspondante.
- **Migrations** : incrémenter la version de `openDatabase` et ajouter un bloc
  `if (oldVersion < N)` dans `_onUpgrade`, sans modifier les migrations existantes.
- **Internationalisation** : ne jamais coder de texte visible en dur ; passer par `l10n`.
- **Erreurs** : lever une sous-classe d'`AppException` et journaliser via `LoggerService`.
- **Qualité** : `flutter analyze` doit rester sans erreur ; formater avec `dart format .`.
- **Tests** : ajouter un test pour toute nouvelle logique métier (modèles, utilitaires,
  repositories).

---

## Licence

Projet privé — tous droits réservés.
