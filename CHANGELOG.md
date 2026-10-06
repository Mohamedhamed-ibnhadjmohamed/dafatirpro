# Changelog — Cohérence Modèles / Base de données / Application

> Ce fichier documente **tous les changements** affectant la cohérence entre les modèles Dart (`lib/data/models/`),
> le schéma SQLite (`lib/data/database/db_helper.dart`), et les callers dans l'application.
> **Toute modification de modèle ou de DB DOIT être reflétée ici.**

---

## DB v9 (actuelle)

### `users`

| Column | Type | Model field | Depuis | Notes |
|--------|------|-------------|--------|-------|
| `id` | INTEGER PK | `User.id` | v1 | |
| `name` | TEXT NOT NULL | `User.name` | v1 | identifiant de connexion (avec email/téléphone) |
| `phone` | TEXT | `User.phone` | v8 | nullable depuis la suppression de l'auth par téléphone |
| `email` | TEXT | `User.email` | v1 | optionnel |
| `password` | TEXT NOT NULL | `User.password` | v1 | hash SHA-256 avec sel applicatif fixe |
| `role` | TEXT DEFAULT 'user' | `UserRole` enum via `.name` | v7 | `'user'` \| `'admin'` (panel admin supprimé) |
| `is_pro` | INTEGER DEFAULT 0 | `User.isPro` | v1 | 0/1 (Pro supprimé) |
| `created_at` | TEXT NOT NULL | `DateTime createdAt` | v8 | ISO 8601, stocké via `toIso8601String()` |
| `avatar_url` | TEXT | `User.avatarUrl` | v9 | optionnel |
| `last_login_at` | TEXT | `DateTime? lastLoginAt` | v9 | ISO 8601, nullable |

### `ledgers`

| Column | Type | Model field | Depuis | Notes |
|--------|------|-------------|--------|-------|
| `id` | INTEGER PK | `Ledger.id` | v1 | |
| `user_id` | INTEGER NOT NULL FK→users | `Ledger.userId` | v1 | |
| `name` | TEXT NOT NULL | `Ledger.name` | v1 | |
| `description` | TEXT | `Ledger.description` | v1 | nullable |
| `budget` | REAL | `Ledger.budget` | v1 | nullable |
| `color` | TEXT DEFAULT '#FF1E3A8A' | `Ledger.color` | v1 | |
| `icon` | TEXT DEFAULT 'book' | `Ledger.icon` | v1 | nom d'icône Material |
| `is_archived` | INTEGER DEFAULT 0 | `Ledger.isArchived` | v9 | 0/1 |
| `created_at` | TEXT NOT NULL | `DateTime createdAt` | v9 | ISO 8601 |
| `updated_at` | TEXT | `DateTime? updatedAt` | v9 | ISO 8601, nullable |

### `entries`

| Column | Type | Model field | Depuis | Notes |
|--------|------|-------------|--------|-------|
| `id` | INTEGER PK | `Entry.id` | v1 | |
| `ledger_id` | INTEGER NOT NULL FK→ledgers | `Entry.ledgerId` | v1 | |
| `type` | TEXT NOT NULL | `EntryType` enum via `.name` | v1 | `'income'` \| `'expense'` |
| `amount` | REAL NOT NULL | `Entry.amount` (double) | v1 | lu via `(map['amount'] as num).toDouble()` |
| `description` | TEXT | `Entry.description` | v1 | nullable |
| `category` | TEXT | `Entry.category` | v1 | nullable, stocke le nom de catégorie |
| `date` | TEXT NOT NULL | `DateTime date` | v9 | auparavant String `YYYY-MM-DD`, maintenant ISO 8601 |
| `is_recurring` | INTEGER DEFAULT 0 | `Entry.isRecurring` | v1 | 0/1 |
| `frequency` | TEXT | `RecurrenceFrequency?` enum via `.name` | v1 | `'daily'` \| `'weekly'` \| `'monthly'` \| `'yearly'` |
| `updated_at` | TEXT | `DateTime? updatedAt` | v9 | ISO 8601, nullable |
| `payment_method` | TEXT | `Entry.paymentMethod` | v9 | nullable |
| `is_archived` | INTEGER DEFAULT 0 | `Entry.isArchived` | v9 | 0/1 |

### `redeem_codes`

| Column | Type | Model field | Depuis | Notes |
|--------|------|-------------|--------|-------|
| `id` | INTEGER PK | `RedeemCode.id` | v7 | |
| `code` | TEXT NOT NULL UNIQUE | `RedeemCode.code` | v7 | |
| `value` | INTEGER NOT NULL | `RedeemCode.value` | v7 | nb de cahiers débloqués |
| `used_by` | INTEGER FK→users | `RedeemCode.usedBy` | v7 | nullable |
| `created_by` | INTEGER FK→users | `RedeemCode.createdBy` | v7 | |

---

## Évolution des migrations

| DB version | Description | Fichier clé |
|------------|-------------|-------------|
| v1 | Création initiale : `users` (email PK), `ledgers`, `entries` | `db_helper.dart` |
| v2 | Ajout `redeem_codes` | `db_helper.dart` |
| v3 | Ajout colonne `role` dans `users` | `db_helper.dart` |
| v4 | Ajout `is_pro` dans `users` | `db_helper.dart` |
| v5–v7 | (non documenté, état intermédiaire) | – |
| **v8** | `phone` remplace `email` comme identifiant de connexion. `email` devient optionnel. `created_at` (String) ajouté. Hash sel passe de email → phone. | `db_helper.dart`, `user.dart`, `password_hasher.dart` |
| **v9** | 7 nouvelles colonnes : `avatar_url`, `last_login_at` (users) ; `is_archived`, `created_at`, `updated_at` (ledgers) ; `updated_at`, `payment_method`, `is_archived` (entries). `date` passe de String `YYYY-MM-DD` → `DateTime` ISO 8601. Tous les modèles deviennent immutables (`copyWith`, `==`, `hashCode`). | `db_helper.dart`, `entry.dart`, `ledger.dart`, `user.dart` |

---

## Mapping modèles → DB

### `User` (`lib/data/models/user.dart`)

| Getter | Type Dart | Stockage DB | Parse |
|--------|-----------|-------------|-------|
| `role` | `UserRole` enum | `'user'` \| `'admin'` (`.name`) | `UserRole.values.firstWhere(...)` |
| `isAdmin` | `bool` | – (calculé) | `role == UserRole.admin` |
| `createdAt` | `DateTime` | ISO 8601 String | `DateTime.parse(map['created_at'])` |
| `lastLoginAt` | `DateTime?` | ISO 8601 String ou null | `map['last_login_at'] != null ? DateTime.parse(...) : null` |

### `Ledger` (`lib/data/models/ledger.dart`)

| Getter | Type Dart | Stockage DB | Parse |
|--------|-----------|-------------|-------|
| `createdAt` | `DateTime` | ISO 8601 String | `DateTime.parse(map['created_at'])` |
| `updatedAt` | `DateTime?` | ISO 8601 String ou null | idem nullable |
| `isArchived` | `bool` | 0/1 INTEGER | `map['is_archived'] == 1` |

### `Entry` (`lib/data/models/entry.dart`)

| Getter | Type Dart | Stockage DB | Parse |
|--------|-----------|-------------|-------|
| `type` | `EntryType` enum | `'income'` \| `'expense'` (`.name`) | `EntryType.values.byName(map['type'])` |
| `amount` | `double` | REAL | `(map['amount'] as num).toDouble()` |
| `date` | `DateTime` | ISO 8601 String | `DateTime.parse(map['date'])` |
| `frequency` | `RecurrenceFrequency?` | `'daily'` \| `'weekly'` \| `'monthly'` \| `'yearly'` (`.name`) ou null | `map['frequency'] != null ? RecurrenceFrequency.values.byName(...) : null` |
| `isRecurring` | `bool` | 0/1 INTEGER | `map['is_recurring'] == 1` |
| `isArchived` | `bool` | 0/1 INTEGER | `map['is_archived'] == 1` |
| `updatedAt` | `DateTime?` | ISO 8601 String ou null | `DateTime.tryParse(map['updated_at'])` |
| `paymentMethod` | `String?` | TEXT ou null | `map['payment_method']` |

---

## Règles de cohérence

1. **Toute nouvelle colonne DB** doit avoir un champ correspondant dans le modèle, un parse dans `fromMap()`, une écriture dans `toMap()`, et un paramètre dans `copyWith()`.
2. **Toute migration** (bump de `_dbVersion` dans `db_helper.dart`) doit :
   - Ajouter la migration dans `_onUpgrade()`
   - Mettre à jour `_onCreate()` pour les nouvelles installations
   - Documenter ici (section Évolution des migrations)
3. **Tout changement de type** (ex: String→DateTime) doit être testé en `fromMap()` ET `toMap()`.
4. **Les enums** sont stockées via `.name` en DB pour la rétrocompatibilité ; lues via `.values.byName()` ou `.values.firstWhere()` selon le besoin.
5. **`amount`** est toujours parsé avec `(map['amount'] as num).toDouble()` pour accepter indifféremment `int` ou `double` de SQLite.
6. **Les booléens** sont stockés en INTEGER 0/1 ; parsés via `== 1`.
7. **`DateTime`** est toujours stocké en ISO 8601 via `toIso8601String()` ; lu via `DateTime.parse()` / `DateTime.tryParse()`.

---

---

## Couche présentation (Screens & Widgets)

### Routes GoRouter

| Route | Screen | Modèle(s) utilisé(s) | Note |
|-------|--------|----------------------|------|
| `/splash` | `SplashScreen` | `SessionManager` | Vérifie onboarding + session |
| `/onboarding` | `OnboardingScreen` | `LocaleProvider`, `ThemeProvider` | 5 pages (langue, pays, 3 slides) |
| `/login` | `LoginScreen` | `UserRepository.login()`, `SessionProvider` | Auth par phone/password |
| `/register` | `RegisterScreen` | `User`, `UserRepository.insertUser()`, `PhoneVerificationScreen` | Vérification SMS simulée avant création |
| `/home` | `DashboardScreen` | `User`, `LedgerRepository`, `EntryRepository` | BalanceCard, LedgerCard, EntryCard |
| `/ledgers` | `LedgersScreen` | `LedgerRepository` | Liste des cahiers, FAB shimmer |
| `/statistics` | `AnalyticsScreen` | `EntryRepository`, `LedgerRepository` | Graphiques fl_chart |
| `/admin` | `AdminScreen` | `User`, `Ledger`, `Entry`, `RedeemCode` | Panel admin (users, codes) |
| `/profile` | `ProfileScreen` | `User`, `UserRepository` | Édition profil, changement password |
| `/settings` | `SettingsScreen` | `ThemeProvider`, `LocaleProvider`, `CurrencyProvider` | Langue, thème, devise |
| `/ledger-detail` | `LedgerDetailScreen` | `Ledger` (extra), `Entry` | Liste des écritures d'un cahier |
| `/add-entry` | `AddEntryScreen` | `Entry`, `EntryType`, `RecurrenceFrequency` | Création/édition écriture |
| `/add-ledger` | `AddLedgerScreen` | `Ledger` (extra) | Création/édition cahier |
| `/recurring-entries` | `RecurringEntriesScreen` | `Entry` (isRecurring) | Gestion des écritures récurrentes |
| `/redeem-code` | `RedeemCodeScreen` | `RedeemCode`, `ProManager` | Activation code Pro |
| `/country-picker` | `CountryPickerScreen` | `CountryModel` | Sélection pays onboarding |
| `/currency-picker` | `CurrencyPickerScreen` | `CurrencyModel` | Sélection devise |

### Widgets réutilisables (`lib/presentation/widgets/`)

| Widget | Modèle(s) / Dépendances | Connecté à DB ? | Rôle |
|--------|------------------------|-----------------|------|
| `DashboardWidgets` | `User`, `Ledger`, `Entry`, `EntryType` | Non (données passées en paramètres) | BalanceCard, LedgerCard, EntryCard, PrimaryButton, AppTextField |
| `EmptyState` | – | Non | Écran vide avec retry |
| `ShimmerFab` | – | Non | FAB animé avec pulse + glow |
| `PasswordField` | – | Non | Champ password avec toggle |
| `ConfirmDialog` | – | Non | Dialogue de confirmation générique |
| `MenuTile` | – | Non | Tile de menu pour settings |
| `AppFilterChip` | – | Non | Filtre par type (income/expense) |
| `PhoneVerificationScreen` | – | Non | Écran de vérification SMS simulée |
| `UserCard` | `User`, `UserRole` | Non | Carte utilisateur (admin panel) |

### Callers directs de la DB (hors repositories)

| Fichier | Tables lues | Tables écrites | Via |
|---------|------------|----------------|-----|
| `session_manager.dart` | `users` | – | `UserRepository.login()` |
| `export_service.dart` | `entries`, `ledgers` | – | `DatabaseHelper` |
| `notification_service.dart` | `entries` | – | `DatabaseHelper` |
| `admin_screen.dart` | `users`, `ledgers`, `entries`, `redeem_codes` | `users`, `redeem_codes` | `AdminRepository` |
| `backup_service.dart` | Toutes | Toutes | Copie/restaure fichier DB |

---

## Système de notifications & Écritures récurrentes

### Fonctionnement

1. **Création** : Lors de l'ajout d'une `Entry` avec `isRecurring: true` et une `frequency` (daily/weekly/monthly/yearly), `AddEntryScreen` appelle `NotificationService.scheduleEntry(entry)`.
2. **Planification** : `NotificationService` utilise `flutter_local_notifications` pour programmer une notification locale à la date de l'écriture répétée selon la fréquence.
3. **Affichage** : La notification s'affiche avec le libellé, le montant et le nom du cahier.
4. **Nettoyage** : `RecurringEntriesScreen` liste toutes les entrées avec `isRecurring == true`. L'utilisateur peut les supprimer, ce qui appelle `NotificationService.cancelNotification(entry.id!)`.

### Fichiers impliqués

| Fichier | Rôle |
|---------|------|
| `lib/data/services/notification_service.dart` | Initialisation, planification, annulation de notifications locales |
| `lib/presentation/screens/recurring_entries_screen.dart` | UI liste + suppression des récurrentes |
| `lib/presentation/screens/add_entry_screen.dart` | Création d'écriture récurrente + schedule |
| `lib/presentation/screens/ledger_detail_screen.dart` | Affichage indicateur récurrence sur les entrées |
| `lib/presentation/widgets/dashboard_widgets.dart` | `EntryCard` : icône `Icons.repeat` si `isRecurring` |
| `lib/core/pro_manager.dart` | Vérification que l'utilisateur est Pro (feature récurrentes réservée Pro) |

### Contrainte Freemium

- Les écritures récurrentes sont une **fonctionnalité Pro**.
- `ProManager.instance.canUseRecurring()` est appelé avant d'afficher l'option dans `AddEntryScreen`.
- Si l'utilisateur n'est pas Pro, un message de verrouillage (`l10n.proFeature`) est affiché.

---

## Système Pro / Freemium

### Architecture

```
ProManager (singleton, SharedPreferences)
  ├── isPro: bool
  ├── canCreateLedger(): bool        → 3 max (free) / illimité (Pro)
  ├── canAddEntry(): bool            → 50 par ledger (free) / illimité (Pro)
  ├── canUseRecurring(): bool        → false (free) / true (Pro)
  ├── canExport(): bool              → false (free) / true (Pro)
  ├── canImport(): bool              → false (free) / true (Pro)
  ├── canBackup(): bool              → false (free) / true (Pro)
  ├── activatePro()                  → set isPro = true
  └── deactivatePro()                → set isPro = false

ProProvider (ChangeNotifier)
  └── encapsule ProManager pour l'UI réactive

RedeemCodeRepository
  ├── redeemCode(code, userId)       → active Pro si code valide
  └── generateCode(value, userId)    → crée un nouveau code (admin)
```

### Limites

| Fonctionnalité | Gratuit | Pro | Vérification |
|---------------|---------|-----|-------------|
| Cahiers | 3 max | Illimité | `LedgerRepository.countByUser()` |
| Écritures par cahier | 50 max | Illimité | `EntryRepository.countByLedger()` |
| Export CSV/PDF | ✗ | ✓ | `ProManager.instance.canExport()` |
| Import CSV | ✗ | ✓ | `ProManager.instance.canImport()` |
| Sauvegarde/Restauration | ✗ | ✓ | `ProManager.instance.canBackup()` |
| Écritures récurrentes | ✗ | ✓ | `ProManager.instance.canUseRecurring()` |
| Budget par cahier | ✗ | ✓ | `ProManager.instance.canUseBudget()` |

### Activation Pro

1. **Achat in-app** : `PurchaseService` → callback → `ProManager.instance.activatePro()`
2. **Code de réduction** : `RedeemCodeScreen` → `RedeemCodeRepository.redeemCode()` → `ProManager.instance.activatePro()`
3. **Admin** : `AdminScreen` → `UserRepository` met à jour `is_pro` en DB → au prochain login, `ProManager` se sync

### Seed admin par défaut

- Téléphone : `99525425`
- Mot de passe : `admin123`
- Rôle : `admin`, Pro : `true`

---

## Clés de traduction (l10n)

Fichier : `lib/l10n/app_localizations.dart` — 300+ clés, 3 langues (fr/en/ar).

### Clés ajoutées par session

| Session | Clés | Description |
|---------|------|-------------|
| Initiale | `appTitle`, `save`, `cancel`, `delete`, `search`, ... | ~30 clés globales |
| Auth | `login`, `register`, `email`, `phone`, `password`, `signIn`, `signUp`, `invalidPhone`, `phoneRequired`, `shortPassword`, `nameRequired`, `passwordMismatch`, `accountCreated`, `wrongCredentials`, `fullName`, `role`, `changeRole` | ~18 clés |
| Navigation | `home`, `ledgers`, `statistics`, `profile`, `settings`, `logout`, `preferences`, `data`, `account` | ~9 clés |
| Entries | `entries`, `income`, `expense`, `amount`, `description`, `date`, `type`, `all`, `noEntries`, `entryAdded/Updated/Deleted`, `confirmDeleteEntry`, `amountRequired`, `invalidAmount`, `recurring`, `frequency`, `daily`, `weekly`, `monthly`, `yearly`, `newEntry`, `editEntry`, `saveIncome/Expense/Changes`, `outOf`, `operations` | ~30 clés |
| Ledgers | `noLedgers`, `newLedger`, `editLedger`, `ledgerName`, `ledgerDesc`, `ledgerCreated/Updated/Deleted`, `deleteLedger`, `confirmDeleteLedger(name)`, `myLedgers`, `quickOverview`, `seeAll`, `goToLedgersTab`, `nbCahierLimit` | ~14 clés |
| Budget | `budget`, `budgetOptional`, `color`, `icon`, `createLedger` | ~5 clés |
| Stats | `breakdown`, `chartBreakdown`, `perLedger`, `ledgerComparison` | ~4 clés |
| Profile | `welcomeUser`, `theme`, `dark`, `light`, `system`, `language`, `french`, `english`, `arabic`, `backup`, `restore`, `noBackup`, `dbRestored`, `exportCsv`, `exportPdf`, `importCsv`, `noEntriesToExport`, `entriesImported`, `changePassword`, `currentPassword`, `newPassword`, `passwordChanged`, `minPasswordLength`, `passwordRequired`, `editProfile`, `profileUpdated`, `deleteAccount`, `confirmDeleteAccount`, `accountDeleted`, `emailAlreadyUsed` | ~30 clés |
| Confirm dialogs | `deleteTitle`, `logoutTitle`, `logoutConfirm`, `logoutLabel` | ~4 clés |
| Settings | `appearance`, `about`, `contact`, `version`, `offline`, `currency`, `country`, `admin` | ~8 clés |
| Admin | `manageUsers`, `view`, `cannotChangeOwnRole`, `adminBadge`, `totalUsers/Ledgers/Entries/Codes`, `codesUsed`, `confirmDeleteUser`, `userDeleted`, `userNotFound`, `entriesCount`, `deleteEntry`, `manageCodes`, `revoke`, `codeRevoked`, `usedBy`, `createdBy`, `searchUsers`, `noUsersFound`, `confirmRevokeCode`, `deleteUserTitle`, `available`, `recentEntries`, `proBadge`, `freeBadge`, `toggleProStatus`, `proStatusUpdated` | ~28 clés |
| Onboarding | `skip`, `next`, `start`, `onboardingTitle1–3`, `onboardingDesc1–3`, `chooseLanguage`, `chooseCountry` | ~10 clés |
| Splash | `splashTitle`, `splashSubtitle` | ~2 clés |
| Errors | `genericError(e)`, `unknownError`, `dbError`, `authError`, `exportError`, `backupError`, `notFoundError`, `notificationError`, `validationError`, `retry`, `unexpectedError`, `restartApp` | ~12 clés |
| Currency | `currencyTnd`, `currencyEur`, `currencyUsd` | ~3 clés |
| Date picker | `selectDate` | ~1 clé |
| Redeem codes | `redeemCode`, `enterRedeemCode`, `codeRequired`, `invalidCode`, `codeRedeemed`, `ledgersAdded`, `generateCode`, `codeValue`, `codeGenerated`, `codeCopied` | ~10 clés |
| Pro | `proFeature`, `unlockPro`, `upgradeToPro`, `ledgerLimitReached`, `entryLimitReached`, `ledgersCount(count)`, `unlimitedLedgers`, `unlimitedEntries`, `exportCsvPdf`, `importCsvFeature`, `backupRestoreFeature`, `recurringFeature`, `budgetPerLedger`, `restorePurchase` | ~14 clés |
| Recurring | `recurringEntries`, `noRecurringEntries`, `nextOccurrence`, `deleteRecurringConfirm` | ~4 clés |
| **Phone verification** | `phoneVerificationTitle`, `phoneVerificationSubtitle`, `phoneVerificationCodeSent`, `phoneVerificationInvalidCode`, `phoneVerificationResend`, `phoneVerificationHint` | **~6 clés (dernière session)** |

### Structure d'une traduction

```dart
String get myKey => _t({'fr': 'texte français', 'en': 'English text', 'ar': 'نص عربي'});
String paramFunc(Object p) => _t({'fr': 'texte $p', 'en': 'text $p', 'ar': 'نص $p'});
```

- La méthode `_t(Map)` retourne la valeur pour la langue courante, avec fallback français.
- Les locales supportées : `fr` (défaut), `en`, `ar` (RTL, via `isRtl` getter).

## Dépendances

| Package | Version | Utilisation |
|---------|---------|-------------|
| `sqflite` | ^2.4.2 | Base de données SQLite |
| `crypto` | ^3.0.7 | Hachage SHA-256 des mots de passe |
| `intl` | any | Formatage de dates et nombres |
| `google_fonts` | ^8.1.0 | Typographie Inter |
| `flutter_slidable` | ^4.0.3 | Actions glissables sur les cartes |
