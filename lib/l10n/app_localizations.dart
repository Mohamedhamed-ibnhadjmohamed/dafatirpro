import 'package:flutter/material.dart';

/// Classe de localisation qui fournit les chaînes de caractères traduites
/// en français, anglais et arabe pour toute l'application.
class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  static const _supportedLocales = [Locale('fr'), Locale('en'), Locale('ar')];
  static const _localeNames = {'fr': 'Français', 'en': 'English', 'ar': 'العربية'};

  /// Liste des locales supportées par l'application.
  static List<Locale> get supportedLocales => _supportedLocales;

  /// Codes de langue supportés (ex: 'fr', 'en', 'ar').
  static List<String> get supportedLanguageCodes => _supportedLocales.map((l) => l.languageCode).toList();

  /// Retourne le nom d'une locale à partir de son code.
  static String localeName(String code) => _localeNames[code] ?? code;

  /// Récupère une instance de [AppLocalizations] depuis le contexte.
  static AppLocalizations of(BuildContext context) {
    return AppLocalizations(Localizations.localeOf(context));
  }

  /// Indique si la locale courante est l'arabe (écriture de droite à gauche).
  bool get isRtl => locale.languageCode == 'ar';

  /// Méthode interne de traduction : retourne la valeur pour la langue courante
  /// ou le français par défaut si la langue n'est pas trouvée.
  String _t(Map<String, String> m) => m[locale.languageCode] ?? m['fr']!;

  // Global
  String get appTitle => _t({'fr': 'DafatirPro / دفاتر برو', 'en': 'DafatirPro', 'ar': 'دفتير برو'});
  String get save => _t({'fr': 'Enregistrer', 'en': 'Save', 'ar': 'حفظ'});
  String get cancel => _t({'fr': 'Annuler', 'en': 'Cancel', 'ar': 'إلغاء'});
  String get delete => _t({'fr': 'Supprimer', 'en': 'Delete', 'ar': 'حذف'});
  String get search => _t({'fr': 'Rechercher...', 'en': 'Search...', 'ar': 'بحث...'});
  String get refresh => _t({'fr': 'Actualiser', 'en': 'Refresh', 'ar': 'تحديث'});
  String get close => _t({'fr': 'Fermer', 'en': 'Close', 'ar': 'إغلاق'});
  String get back => _t({'fr': 'Retour', 'en': 'Back', 'ar': 'رجوع'});
  String get confirm => _t({'fr': 'Confirmer', 'en': 'Confirm', 'ar': 'تأكيد'});
  String get error => _t({'fr': 'Erreur', 'en': 'Error', 'ar': 'خطأ'});
  String get success => _t({'fr': 'Succès', 'en': 'Success', 'ar': 'نجاح'});
  String get loading => _t({'fr': 'Chargement...', 'en': 'Loading...', 'ar': 'جار التحميل...'});
  String get noData => _t({'fr': 'Aucune donnée', 'en': 'No data', 'ar': 'لا توجد بيانات'});
  String get edit => _t({'fr': 'Modifier', 'en': 'Edit', 'ar': 'تعديل'});

  // Auth
  String get login => _t({'fr': 'Connexion', 'en': 'Login', 'ar': 'تسجيل الدخول'});
  String get register => _t({'fr': "S'inscrire", 'en': 'Sign up', 'ar': 'إنشاء حساب'});
  String get email => _t({'fr': 'Email (optionnel)', 'en': 'Email (optional)', 'ar': 'البريد الإلكتروني (اختياري)'});
  String get phone => _t({'fr': 'Numéro de téléphone', 'en': 'Phone number', 'ar': 'رقم الهاتف'});
  String get password => _t({'fr': 'Mot de passe', 'en': 'Password', 'ar': 'كلمة المرور'});
  String get confirmPassword => _t({'fr': 'Confirmer le mot de passe', 'en': 'Confirm password', 'ar': 'تأكيد كلمة المرور'});
  String get welcome => _t({'fr': 'Bienvenue sur DafatirPro', 'en': 'Welcome to DafatirPro', 'ar': 'مرحبًا بك في دفتير برو'});
  String get noAccount => _t({'fr': "Pas encore de compte ? ", 'en': "Don't have an account? ", 'ar': 'ليس لديك حساب؟ '});
  String get alreadyAccount => _t({'fr': 'Déjà inscrit ? ', 'en': 'Already registered? ', 'ar': 'لديك حساب بالفعل؟ '});
  String get signIn => _t({'fr': 'Se connecter', 'en': 'Sign in', 'ar': 'تسجيل الدخول'});
  String get signUp => _t({'fr': "S'inscrire", 'en': 'Sign up', 'ar': 'إنشاء حساب'});
  String get invalidPhone => _t({'fr': 'Numéro de téléphone invalide', 'en': 'Invalid phone number', 'ar': 'رقم هاتف غير صالح'});
  String get phoneRequired => _t({'fr': 'Numéro de téléphone requis', 'en': 'Phone number required', 'ar': 'رقم الهاتف مطلوب'});
  String get phoneInvalid => _t({'fr': 'Numéro invalide (min. 8 chiffres)', 'en': 'Invalid number (min. 8 digits)', 'ar': 'رقم غير صالح (8 أرقام على الأقل)'});
  String get emailInvalid => _t({'fr': 'Adresse email invalide', 'en': 'Invalid email address', 'ar': 'عنوان بريد إلكتروني غير صالح'});
  String get shortPassword => _t({'fr': 'Mot de passe trop court', 'en': 'Password too short', 'ar': 'كلمة المرور قصيرة جدًا'});
  String get nameRequired => _t({'fr': 'Nom requis', 'en': 'Name required', 'ar': 'الاسم مطلوب'});
  String get passwordMismatch => _t({'fr': 'Mots de passe différents', 'en': 'Passwords do not match', 'ar': 'كلمتا المرور غير متطابقتين'});
  String get accountCreated => _t({'fr': 'Compte créé avec succès !', 'en': 'Account created successfully!', 'ar': 'تم إنشاء الحساب بنجاح!'});
  String get wrongCredentials => _t({'fr': 'Identifiant ou mot de passe incorrect', 'en': 'Wrong identifier or password', 'ar': 'المعرّف أو كلمة المرور خاطئة'});
  String get continueWithoutAccount => _t({'fr': 'Continuer sans compte', 'en': 'Continue without an account', 'ar': 'المتابعة بدون حساب'});
  String get orLabel => _t({'fr': 'ou', 'en': 'or', 'ar': 'أو'});
  String get localMode => _t({'fr': 'Mode local', 'en': 'Local mode', 'ar': 'الوضع المحلي'});
  String get localUser => _t({'fr': 'Utilisateur local', 'en': 'Local user', 'ar': 'مستخدم محلي'});
  String get localModeHint => _t({'fr': 'Vos données sont enregistrées uniquement sur cet appareil. Créez un compte pour les protéger par un mot de passe.', 'en': 'Your data is stored only on this device. Create an account to protect it with a password.', 'ar': 'يتم تخزين بياناتك على هذا الجهاز فقط. أنشئ حسابًا لحمايتها بكلمة مرور.'});
  String get createAccount => _t({'fr': 'Créer un compte', 'en': 'Create an account', 'ar': 'إنشاء حساب'});
  String get signInToAccount => _t({'fr': 'Se connecter à un compte', 'en': 'Sign in to an account', 'ar': 'تسجيل الدخول إلى حساب'});
  String get exitLocalMode => _t({'fr': 'Quitter le mode local', 'en': 'Exit local mode', 'ar': 'الخروج من الوضع المحلي'});
  String get exitLocalModeConfirm => _t({'fr': 'Vous pourrez continuer en mode local plus tard. Vos données resteront sur cet appareil.', 'en': 'You can continue in local mode later. Your data will remain on this device.', 'ar': 'يمكنك المتابعة في الوضع المحلي لاحقًا. ستبقى بياناتك على هذا الجهاز.'});
  String get localDataMoved => _t({'fr': 'Vos données locales ont été rattachées à votre nouveau compte.', 'en': 'Your local data has been linked to your new account.', 'ar': 'تم ربط بياناتك المحلية بحسابك الجديد.'});
  String get fullName => _t({'fr': 'Nom complet', 'en': 'Full name', 'ar': 'الاسم الكامل'});
  String get identifier => _t({'fr': 'Identifiant', 'en': 'Identifier', 'ar': 'المعرّف'});
  String get role => _t({'fr': 'Rôle', 'en': 'Role', 'ar': 'الدور'});
  String get changeRole => _t({'fr': 'Changer rôle', 'en': 'Change role', 'ar': 'تغيير الدور'});

  // Navigation
  String get home => _t({'fr': 'Accueil', 'en': 'Home', 'ar': 'الرئيسية'});
  String get ledgers => _t({'fr': 'Cahiers', 'en': 'Ledgers', 'ar': 'الدفاتر'});
  String get statistics => _t({'fr': 'Analyses', 'en': 'Analytics', 'ar': 'تحليلات'});
  String get profile => _t({'fr': 'Profil', 'en': 'Profile', 'ar': 'الملف الشخصي'});
  String get settings => _t({'fr': 'Paramètres', 'en': 'Settings', 'ar': 'الإعدادات'});
  String get logout => _t({'fr': 'Déconnexion', 'en': 'Logout', 'ar': 'تسجيل الخروج'});
  String get preferences => _t({'fr': 'Préférences', 'en': 'Preferences', 'ar': 'التفضيلات'});
  String get data => _t({'fr': 'Données', 'en': 'Data', 'ar': 'البيانات'});
  String get account => _t({'fr': 'Compte', 'en': 'Account', 'ar': 'الحساب'});

  // Entries
  String get entries => _t({'fr': 'Écritures', 'en': 'Entries', 'ar': 'القيود'});
  String get income => _t({'fr': 'Revenu', 'en': 'Income', 'ar': 'دخل'});
  String get expense => _t({'fr': 'Dépense', 'en': 'Expense', 'ar': 'مصروف'});
  String get incomes => _t({'fr': 'Revenus', 'en': 'Incomes', 'ar': 'الدخل'});
  String get expenses => _t({'fr': 'Dépenses', 'en': 'Expenses', 'ar': 'المصروفات'});
  String get totalBalance => _t({'fr': 'Solde global', 'en': 'Total balance', 'ar': 'الرصيد الإجمالي'});
  String get netBalance => _t({'fr': 'Bilan net', 'en': 'Net balance', 'ar': 'صافي الرصيد'});
  String get balance => _t({'fr': 'Solde', 'en': 'Balance', 'ar': 'الرصيد'});
  String get amount => _t({'fr': 'Montant', 'en': 'Amount', 'ar': 'المبلغ'});
  String get description => _t({'fr': 'Description', 'en': 'Description', 'ar': 'الوصف'});
  String get date => _t({'fr': 'Date', 'en': 'Date', 'ar': 'التاريخ'});
  String get type => _t({'fr': 'Type', 'en': 'Type', 'ar': 'النوع'});
  String get all => _t({'fr': 'Tout', 'en': 'All', 'ar': 'الكل'});
  String get noEntries => _t({'fr': 'Aucune écriture', 'en': 'No entries', 'ar': 'لا توجد قيود'});
  String get entryAdded => _t({'fr': 'Écriture ajoutée', 'en': 'Entry added', 'ar': 'تمت إضافة القيد'});
  String get entryUpdated => _t({'fr': 'Écriture modifiée', 'en': 'Entry updated', 'ar': 'تم تحديث القيد'});
  String get entryDeleted => _t({'fr': 'Écriture supprimée', 'en': 'Entry deleted', 'ar': 'تم حذف القيد'});
  String get confirmDeleteEntry => _t({'fr': 'Cette écriture sera supprimée définitivement.', 'en': 'This entry will be permanently deleted.', 'ar': 'سيتم حذف هذا القيد نهائيًا.'});
  String get amountRequired => _t({'fr': 'Montant requis', 'en': 'Amount required', 'ar': 'المبلغ مطلوب'});
  String get invalidAmount => _t({'fr': 'Montant invalide', 'en': 'Invalid amount', 'ar': 'المبلغ غير صالح'});
  String get recurring => _t({'fr': 'Opération récurrente', 'en': 'Recurring transaction', 'ar': 'معاملة متكررة'});
  String get frequency => _t({'fr': 'Fréquence', 'en': 'Frequency', 'ar': 'التكرار'});
  String get daily => _t({'fr': 'Quotidien', 'en': 'Daily', 'ar': 'يومي'});
  String get weekly => _t({'fr': 'Hebdomadaire', 'en': 'Weekly', 'ar': 'أسبوعي'});
  String get monthly => _t({'fr': 'Mensuel', 'en': 'Monthly', 'ar': 'شهري'});
  String get yearly => _t({'fr': 'Annuel', 'en': 'Yearly', 'ar': 'سنوي'});
  String get newEntry => _t({'fr': 'Nouvelle écriture', 'en': 'New entry', 'ar': 'قيد جديد'});
  String get editEntry => _t({'fr': "Modifier l'écriture", 'en': 'Edit entry', 'ar': 'تعديل القيد'});
  String get saveIncome => _t({'fr': 'Enregistrer le revenu', 'en': 'Save income', 'ar': 'حفظ الدخل'});
  String get saveExpense => _t({'fr': 'Enregistrer la dépense', 'en': 'Save expense', 'ar': 'حفظ المصروف'});
  String get saveChanges => _t({'fr': 'Enregistrer les modifications', 'en': 'Save changes', 'ar': 'حفظ التغييرات'});
  String get outOf => _t({'fr': 'sur', 'en': 'of', 'ar': 'من'});
  String get operations => _t({'fr': 'opération', 'en': 'operation', 'ar': 'عملية'});
  String get operationsPlural => _t({'fr': 'opérations', 'en': 'operations', 'ar': 'عمليات'});

  // Ledgers
  String get noLedgers => _t({'fr': "Aucun cahier pour l'instant", 'en': 'No ledgers yet', 'ar': 'لا توجد دفاتر بعد'});
  String get newLedger => _t({'fr': 'Nouveau cahier', 'en': 'New ledger', 'ar': 'دفتر جديد'});
  String get editLedger => _t({'fr': 'Modifier le cahier', 'en': 'Edit ledger', 'ar': 'تعديل الدفتر'});
  String get ledgerName => _t({'fr': 'Nom du cahier', 'en': 'Ledger name', 'ar': 'اسم الدفتر'});
  String get ledgerDesc => _t({'fr': 'Description (optionnel)', 'en': 'Description (optional)', 'ar': 'الوصف (اختياري)'});
  String get ledgerCreated => _t({'fr': 'Cahier créé avec succès', 'en': 'Ledger created successfully', 'ar': 'تم إنشاء الدفتر بنجاح'});
  String get ledgerUpdated => _t({'fr': 'Cahier modifié', 'en': 'Ledger updated', 'ar': 'تم تحديث الدفتر'});
  String get ledgerDeleted => _t({'fr': 'Cahier supprimé', 'en': 'Ledger deleted', 'ar': 'تم حذف الدفتر'});
  String get deleteLedger => _t({'fr': 'Supprimer le cahier', 'en': 'Delete ledger', 'ar': 'حذف الدفتر'});
  String get ledgerActions => _t({'fr': 'Actions du cahier', 'en': 'Ledger actions', 'ar': 'إجراءات الدفتر'});
  String confirmDeleteLedger(String name) => _t({'fr': 'Supprimer "$name" ainsi que toutes ses écritures ?', 'en': 'Delete "$name" and all its entries?', 'ar': 'حذف "$name" وجميع قيوده؟'});
  String get myLedgers => _t({'fr': 'Mes cahiers', 'en': 'My ledgers', 'ar': 'دفاتري'});
  String get quickOverview => _t({'fr': 'Aperçu rapide', 'en': 'Quick overview', 'ar': 'نظرة سريعة'});
  String get seeAll => _t({'fr': 'Voir tout', 'en': 'See all', 'ar': 'عرض الكل'});
  String get goToLedgersTab => _t({'fr': "Allez dans l'onglet Cahiers pour en créer un", 'en': 'Go to the Ledgers tab to create one', 'ar': 'انتقل إلى علامة التبويب دفاتر لإنشاء واحد'});
  String get nbCahierLimit => _t({'fr': 'Limite de cahiers atteinte', 'en': 'Ledger limit reached', 'ar': 'تم الوصول إلى حد الدفاتر'});

  // Budget
  String get budget => _t({'fr': 'Budget', 'en': 'Budget', 'ar': 'الميزانية'});
  String get budgetOptional => _t({'fr': 'Budget (optionnel)', 'en': 'Budget (optional)', 'ar': 'الميزانية (اختياري)'});
  String get color => _t({'fr': 'Couleur', 'en': 'Color', 'ar': 'اللون'});
  String get icon => _t({'fr': 'Icône', 'en': 'Icon', 'ar': 'الأيقونة'});
  String get createLedger => _t({'fr': 'Créer le cahier', 'en': 'Create ledger', 'ar': 'إنشاء الدفتر'});

  // Stats
  String get breakdown => _t({'fr': 'Répartition', 'en': 'Breakdown', 'ar': 'التوزيع'});
  String get chartBreakdown => _t({'fr': 'Répartition graphique', 'en': 'Chart breakdown', 'ar': 'التوزيع البياني'});
  String get perLedger => _t({'fr': 'Par cahier', 'en': 'Per ledger', 'ar': 'حسب الدفتر'});
  String get ledgerComparison => _t({'fr': 'Comparatif par cahier', 'en': 'Ledger comparison', 'ar': 'مقارنة الدفاتر'});

  // Profile
  String get welcomeUser => _t({'fr': 'Bienvenue', 'en': 'Welcome', 'ar': 'مرحبًا'});
  String get theme => _t({'fr': 'Thème', 'en': 'Theme', 'ar': 'المظهر'});
  String get dark => _t({'fr': 'Sombre', 'en': 'Dark', 'ar': 'داكن'});
  String get light => _t({'fr': 'Clair', 'en': 'Light', 'ar': 'فاتح'});
  String get system => _t({'fr': 'Système', 'en': 'System', 'ar': 'النظام'});
  String get language => _t({'fr': 'Langue', 'en': 'Language', 'ar': 'اللغة'});
  String get french => _t({'fr': 'Français', 'en': 'French', 'ar': 'الفرنسية'});
  String get english => _t({'fr': 'Anglais', 'en': 'English', 'ar': 'الإنجليزية'});
  String get arabic => _t({'fr': 'Arabe', 'en': 'Arabic', 'ar': 'العربية'});
  String get backup => _t({'fr': 'Sauvegarder', 'en': 'Backup', 'ar': 'نسخ احتياطي'});
  String get restore => _t({'fr': 'Restaurer', 'en': 'Restore', 'ar': 'استعادة'});
  String get noBackup => _t({'fr': 'Aucune sauvegarde trouvée', 'en': 'No backup found', 'ar': 'لم يتم العثور على نسخة احتياطية'});
  String get dbRestored => _t({'fr': "Base restaurée. Redémarrez l'application.", 'en': 'Database restored. Restart the app.', 'ar': 'تمت استعادة قاعدة البيانات. أعد تشغيل التطبيق.'});
  String get exportCsv => _t({'fr': 'Exporter CSV', 'en': 'Export CSV', 'ar': 'تصدير CSV'});
  String get exportPdf => _t({'fr': 'Exporter PDF', 'en': 'Export PDF', 'ar': 'تصدير PDF'});
  String get importCsv => _t({'fr': 'Importer CSV', 'en': 'Import CSV', 'ar': 'استيراد CSV'});
  String get noEntriesToExport => _t({'fr': 'Aucune écriture à exporter', 'en': 'No entries to export', 'ar': 'لا توجد قيود للتصدير'});
  String get entriesImported => _t({'fr': 'écritures importées', 'en': 'entries imported', 'ar': 'تم استيراد القيود'});

  // Confirm dialogs
  String get deleteTitle => _t({'fr': 'Supprimer ?', 'en': 'Delete?', 'ar': 'حذف؟'});
  String get logoutTitle => _t({'fr': 'Déconnexion', 'en': 'Logout', 'ar': 'تسجيل الخروج'});
  String get logoutConfirm => _t({'fr': 'Voulez-vous vous déconnecter ?', 'en': 'Do you want to log out?', 'ar': 'هل تريد تسجيل الخروج؟'});
  String get logoutLabel => _t({'fr': 'Se déconnecter', 'en': 'Log out', 'ar': 'تسجيل الخروج'});

  //Settings
  String get appearance => _t({'fr': 'Apparence', 'en': 'Appearance', 'ar': 'المظهر'});
  String get about => _t({'fr': 'À propos', 'en': 'About', 'ar': 'حول'});
  String get contact => _t({'fr': 'Contact', 'en': 'Contact', 'ar': 'اتصال'});
  String get version => _t({'fr': 'Version', 'en': 'Version', 'ar': 'الإصدار'});
  String get offline => _t({'fr': 'Hors-ligne', 'en': 'Offline', 'ar': 'غير متصل'});
  String get currency => _t({'fr': 'Devise', 'en': 'Currency', 'ar': 'العملة'});
  String get country => _t({'fr': 'Pays', 'en': 'Country', 'ar': 'البلد'});
  String get admin => _t({'fr': 'Administration', 'en': 'Administration', 'ar': 'الإدارة'});
  String get manageUsers => _t({'fr': 'Gérer les utilisateurs', 'en': 'Manage users', 'ar': 'إدارة المستخدمين'});
  String get view => _t({'fr': 'Voir', 'en': 'View', 'ar': 'عرض'});
  String get cannotChangeOwnRole => _t({'fr': 'Vous ne pouvez pas changer votre propre rôle', 'en': 'You cannot change your own role', 'ar': 'لا يمكنك تغيير دورك الخاص'});
  String get adminBadge => _t({'fr': 'Admin', 'en': 'Admin', 'ar': 'مدير'});
  String get totalUsers => _t({'fr': 'Utilisateurs', 'en': 'Users', 'ar': 'المستخدمين'});
  String get totalLedgers => _t({'fr': 'Cahiers', 'en': 'Ledgers', 'ar': 'الدفاتر'});
  String get totalEntries => _t({'fr': 'Écritures', 'en': 'Entries', 'ar': 'القيود'});
  String get totalCodes => _t({'fr': 'Codes', 'en': 'Codes', 'ar': 'الرموز'});
  String get codesUsed => _t({'fr': 'Codes utilisés', 'en': 'Codes used', 'ar': 'الرموز المستخدمة'});
  String get confirmDeleteUser => _t({'fr': "Toutes les données de cet utilisateur seront supprimées définitivement (cahiers, écritures).", 'en': 'All data of this user will be permanently deleted (ledgers, entries).', 'ar': 'سيتم حذف جميع بيانات هذا المستخدم نهائيًا (الدفاتر والقيود).'});
  String get userDeleted => _t({'fr': 'Utilisateur supprimé', 'en': 'User deleted', 'ar': 'تم حذف المستخدم'});
  String get userNotFound => _t({'fr': 'Utilisateur introuvable', 'en': 'User not found', 'ar': 'المستخدم غير موجود'});
  String get entriesCount => _t({'fr': 'écritures', 'en': 'entries', 'ar': 'قيد'});
  String get deleteEntry => _t({'fr': "Supprimer l'écriture", 'en': 'Delete entry', 'ar': 'حذف القيد'});
  String get manageCodes => _t({'fr': 'Gérer les codes', 'en': 'Manage codes', 'ar': 'إدارة الرموز'});
  String get revoke => _t({'fr': 'Révoquer', 'en': 'Revoke', 'ar': 'إلغاء'});
  String get codeRevoked => _t({'fr': 'Code révoqué', 'en': 'Code revoked', 'ar': 'تم إلغاء الرمز'});
  String get usedBy => _t({'fr': 'Utilisé par', 'en': 'Used by', 'ar': 'مستخدم من قبل'});
  String get createdBy => _t({'fr': 'Créé par', 'en': 'Created by', 'ar': 'تم الإنشاء بواسطة'});
  String get searchUsers => _t({'fr': 'Rechercher un utilisateur...', 'en': 'Search user...', 'ar': 'البحث عن مستخدم...'});
  String get noUsersFound => _t({'fr': 'Aucun utilisateur trouvé', 'en': 'No users found', 'ar': 'لم يتم العثور على مستخدمين'});
  String get confirmRevokeCode => _t({'fr': 'Ce code sera supprimé définitivement.', 'en': 'This code will be permanently deleted.', 'ar': 'سيتم حذف هذا الرمز نهائيًا.'});
  String get deleteUserTitle => _t({'fr': 'Supprimer cet utilisateur ?', 'en': 'Delete this user?', 'ar': 'حذف هذا المستخدم؟'});
  String get available => _t({'fr': 'Disponible', 'en': 'Available', 'ar': 'متاح'});
  String get recentEntries => _t({'fr': 'Dernières écritures', 'en': 'Recent entries', 'ar': 'أحدث القيود'});
  String get proBadge => _t({'fr': 'Pro', 'en': 'Pro', 'ar': 'برو'});
  String get freeBadge => _t({'fr': 'Gratuit', 'en': 'Free', 'ar': 'مجاني'});
  String get toggleProStatus => _t({'fr': 'Pro', 'en': 'Toggle Pro', 'ar': 'تبديل Pro'});
  String get proStatusUpdated => _t({'fr': 'Statut Pro modifié', 'en': 'Pro status updated', 'ar': 'تم تحديث حالة Pro'});

  // Onboarding
  String get skip => _t({'fr': 'Passer', 'en': 'Skip', 'ar': 'تخطي'});
  String get next => _t({'fr': 'Suivant', 'en': 'Next', 'ar': 'التالي'});
  String get start => _t({'fr': 'Commencer', 'en': 'Start', 'ar': 'ابدأ'});
  String get onboardingTitle1 => _t({'fr': 'Gérez vos finances', 'en': 'Manage your finances', 'ar': 'إدارة أموالك'});
  String get onboardingDesc1 => _t({'fr': 'Suivez vos revenus et dépenses dans plusieurs cahiers', 'en': 'Track your income and expenses in multiple ledgers', 'ar': 'تتبع دخلك ومصروفاتك في دفاتر متعددة'});
  String get onboardingTitle2 => _t({'fr': 'Visualisez vos stats', 'en': 'Visualize your stats', 'ar': 'تصور إحصائياتك'});
  String get onboardingDesc2 => _t({'fr': 'Des graphiques clairs pour comprendre vos habitudes', 'en': 'Clear charts to understand your habits', 'ar': 'رسوم بيانية واضحة لفهم عاداتك'});
  String get onboardingTitle3 => _t({'fr': 'Données sécurisées', 'en': 'Secure data', 'ar': 'بيانات آمنة'});
  String get onboardingDesc3 => _t({'fr': 'Vos informations restent sur votre appareil, hors-ligne', 'en': 'Your data stays on your device, offline', 'ar': 'بياناتك تبقى على جهازك، بدون إنترنت'});
  String get chooseLanguage => _t({'fr': 'Choisissez votre langue', 'en': 'Choose your language', 'ar': 'اختر لغتك'});
  String get chooseCountry => _t({'fr': 'Choisissez votre pays', 'en': 'Choose your country', 'ar': 'اختر بلدك'});

  // Splash
  String get splashTitle => _t({'fr': 'DafatirPro', 'en': 'DafatirPro', 'ar': 'دفتير برو'});
  String get splashSubtitle => _t({'fr': 'دفاتر برو', 'en': 'Personal Finance Manager', 'ar': 'مدير الشؤون المالية الشخصية'});

  // Errors
  String genericError(Object e) => _t({'fr': 'Erreur: $e', 'en': 'Error: $e', 'ar': 'خطأ: $e'});
  String get unknownError => _t({'fr': 'Une erreur est survenue', 'en': 'An error occurred', 'ar': 'حدث خطأ'});
  String get dbError => _t({'fr': 'Erreur de base de données', 'en': 'Database error', 'ar': 'خطأ في قاعدة البيانات'});
  String get authError => _t({'fr': 'Erreur d\'authentification', 'en': 'Authentication error', 'ar': 'خطأ في المصادقة'});
  String get exportError => _t({'fr': 'Erreur lors de l\'export', 'en': 'Export error', 'ar': 'خطأ في التصدير'});
  String get backupError => _t({'fr': 'Erreur de sauvegarde', 'en': 'Backup error', 'ar': 'خطأ في النسخ الاحتياطي'});
  String get notFoundError => _t({'fr': 'Élément introuvable', 'en': 'Element not found', 'ar': 'العنصر غير موجود'});
  String get notificationError => _t({'fr': 'Erreur de notification', 'en': 'Notification error', 'ar': 'خطأ في الإشعار'});
  String get validationError => _t({'fr': 'Données invalides', 'en': 'Invalid data', 'ar': 'بيانات غير صالحة'});
  String get retry => _t({'fr': 'Réessayer', 'en': 'Retry', 'ar': 'إعادة المحاولة'});
  String get unexpectedError => _t({'fr': 'Une erreur inattendue est survenue', 'en': 'An unexpected error occurred', 'ar': 'حدث خطأ غير متوقع'});
  String get restartApp => _t({'fr': 'Veuillez redémarrer l\'application', 'en': 'Please restart the application', 'ar': 'يرجى إعادة تشغيل التطبيق'});

  // Currency names
  String get currencyTnd => _t({'fr': 'Dinar tunisien (TND)', 'en': 'Tunisian Dinar (TND)', 'ar': 'دينار تونسي (TND)'});
  String get currencyEur => _t({'fr': 'Euro (EUR)', 'en': 'Euro (EUR)', 'ar': 'يورو (EUR)'});
  String get currencyUsd => _t({'fr': 'Dollar (USD)', 'en': 'US Dollar (USD)', 'ar': 'دولار (USD)'});

  // Profile
  String get changePassword => _t({'fr': 'Changer le mot de passe', 'en': 'Change password', 'ar': 'تغيير كلمة المرور'});
  String get currentPassword => _t({'fr': 'Mot de passe actuel', 'en': 'Current password', 'ar': 'كلمة المرور الحالية'});
  String get newPassword => _t({'fr': 'Nouveau mot de passe', 'en': 'New password', 'ar': 'كلمة المرور الجديدة'});
  String get passwordChanged => _t({'fr': 'Mot de passe modifié avec succès', 'en': 'Password changed successfully', 'ar': 'تم تغيير كلمة المرور بنجاح'});
  String get minPasswordLength => _t({'fr': 'Au moins 6 caractères', 'en': 'At least 6 characters', 'ar': '6 أحرف على الأقل'});
  String get passwordRequired => _t({'fr': 'Mot de passe requis', 'en': 'Password required', 'ar': 'كلمة المرور مطلوبة'});

  // Recurring entries
  String get recurringEntries => _t({'fr': 'Écritures récurrentes', 'en': 'Recurring entries', 'ar': 'القيود المتكررة'});
  String get noRecurringEntries => _t({'fr': 'Aucune écriture récurrente', 'en': 'No recurring entries', 'ar': 'لا توجد قيود متكررة'});
  String get nextOccurrence => _t({'fr': 'Prochaine échéance', 'en': 'Next occurrence', 'ar': 'الاستحقاق القادم'});
  String get deleteRecurringConfirm => _t({'fr': 'Cette écriture récurrente sera supprimée définitivement.', 'en': 'This recurring entry will be permanently deleted.', 'ar': 'سيتم حذف هذا القيد المتكرر نهائيًا.'});

  // Profile editing
  String get editProfile => _t({'fr': 'Modifier le profil', 'en': 'Edit profile', 'ar': 'تعديل الملف الشخصي'});
  String get profileUpdated => _t({'fr': 'Profil mis à jour', 'en': 'Profile updated', 'ar': 'تم تحديث الملف الشخصي'});
  String get deleteAccount => _t({'fr': 'Supprimer le compte', 'en': 'Delete account', 'ar': 'حذف الحساب'});
  String get confirmDeleteAccount => _t({'fr': 'Voulez-vous vraiment supprimer votre compte ? Toutes vos données seront perdues.', 'en': 'Are you sure you want to delete your account? All your data will be lost.', 'ar': 'هل أنت متأكد من حذف حسابك؟ سيتم فقدان جميع بياناتك.'});
  String get accountDeleted => _t({'fr': 'Compte supprimé', 'en': 'Account deleted', 'ar': 'تم حذف الحساب'});
  String get emailAlreadyUsed => _t({'fr': 'Cet email est déjà utilisé', 'en': 'This email is already in use', 'ar': 'هذا البريد الإلكتروني مستخدم بالفعل'});

  // Pro
  String get proFeature => _t({'fr': 'Fonctionnalité Pro', 'en': 'Pro feature', 'ar': 'ميزة Pro'});
  String get unlockPro => _t({'fr': 'Passer à Pro', 'en': 'Unlock Pro', 'ar': 'ترقية إلى Pro'});
  String get upgradeToPro => _t({'fr': 'Passer à Pro', 'en': 'Upgrade to Pro', 'ar': 'ترقية إلى Pro'});
  String get ledgerLimitReached => _t({'fr': 'Limite de cahiers atteinte (3 max en gratuit). Passez à Pro pour un accès illimité.', 'en': 'Ledger limit reached (3 max free). Upgrade to Pro for unlimited access.', 'ar': 'تم الوصول إلى حد الدفاتر (3 كحد أقصى مجانًا). قم بالترقية إلى Pro للوصول غير المحدود.'});
  String get entryLimitReached => _t({'fr': 'Limite d\'écritures atteinte (50 par cahier en gratuit). Passez à Pro pour un accès illimité.', 'en': 'Entry limit reached (50 per ledger free). Upgrade to Pro for unlimited access.', 'ar': 'تم الوصول إلى حد القيود (50 لكل دفتر مجانًا). قم بالترقية إلى Pro للوصول غير المحدود.'});
  String ledgersCount(int count) => _t({'fr': '$count cahier${count > 1 ? 's' : ''}', 'en': '$count ledger${count > 1 ? 's' : ''}', 'ar': '$count دفتر${count > 1 ? 'ات' : ''}'});
  String get unlimitedLedgers => _t({'fr': 'Cahiers illimités', 'en': 'Unlimited ledgers', 'ar': 'دفاتر غير محدودة'});
  String get unlimitedEntries => _t({'fr': 'Écritures illimitées', 'en': 'Unlimited entries', 'ar': 'قيود غير محدودة'});
  String get exportCsvPdf => _t({'fr': 'Export CSV & PDF', 'en': 'Export CSV & PDF', 'ar': 'تصدير CSV و PDF'});
  String get importCsvFeature => _t({'fr': 'Import CSV', 'en': 'Import CSV', 'ar': 'استيراد CSV'});
  String get backupRestoreFeature => _t({'fr': 'Sauvegarde & restauration', 'en': 'Backup & restore', 'ar': 'نسخ احتياطي واستعادة'});
  String get recurringFeature => _t({'fr': 'Entrées récurrentes', 'en': 'Recurring entries', 'ar': 'قيود متكررة'});
  String get budgetPerLedger => _t({'fr': 'Budget par cahier', 'en': 'Budget per ledger', 'ar': 'ميزانية لكل دفتر'});
  String get restorePurchase => _t({'fr': 'Restaurer l\'achat', 'en': 'Restore purchase', 'ar': 'استعادة الشراء'});

  // Phone verification
  String get phoneVerificationTitle => _t({'fr': 'Vérification du téléphone', 'en': 'Phone verification', 'ar': 'التحقق من الهاتف'});
  String get phoneVerificationSubtitle => _t({'fr': 'Entrez le code à 6 chiffres reçu par SMS', 'en': 'Enter the 6-digit code received by SMS', 'ar': 'أدخل الرمز المكون من 6 أرقام المستلم عبر الرسائل القصيرة'});
  String get phoneVerificationCodeSent => _t({'fr': 'Code de vérification simulé :', 'en': 'Simulated verification code:', 'ar': 'رمز التحقق المحاكي:'});
  String get phoneVerificationInvalidCode => _t({'fr': 'Code invalide, réessayez', 'en': 'Invalid code, try again', 'ar': 'رمز غير صالح، حاول مرة أخرى'});
  String get phoneVerificationResend => _t({'fr': 'Renvoyer le code', 'en': 'Resend code', 'ar': 'إعادة إرسال الرمز'});
  String get phoneVerificationHint => _t({'fr': 'Code à 6 chiffres', 'en': '6-digit code', 'ar': 'رمز من 6 أرقام'});

  // Date picker
  String get selectDate => _t({'fr': 'Sélectionner une date', 'en': 'Select a date', 'ar': 'اختيار تاريخ'});

  // Redeem codes
  String get redeemCode => _t({'fr': 'Activer un code', 'en': 'Redeem a code', 'ar': 'تفعيل رمز'});
  String get enterRedeemCode => _t({'fr': 'Entrez votre code', 'en': 'Enter your code', 'ar': 'أدخل رمزك'});
  String get codeRequired => _t({'fr': 'Code requis', 'en': 'Code required', 'ar': 'الرمز مطلوب'});
  String get invalidCode => _t({'fr': 'Code invalide ou déjà utilisé', 'en': 'Invalid or already used code', 'ar': 'رمز غير صالح أو مستخدم بالفعل'});
  String get codeRedeemed => _t({'fr': 'Code activé avec succès', 'en': 'Code redeemed successfully', 'ar': 'تم تفعيل الرمز بنجاح'});
  String get ledgersAdded => _t({'fr': 'cahier(s) ajouté(s)', 'en': 'ledger(s) added', 'ar': 'دفاتر مضافة'});
  String get generateCode => _t({'fr': 'Générer un code', 'en': 'Generate a code', 'ar': 'إنشاء رمز'});
  String get codeValue => _t({'fr': 'Nombre de cahiers', 'en': 'Number of ledgers', 'ar': 'عدد الدفاتر'});
  String get codeGenerated => _t({'fr': 'Code généré avec succès', 'en': 'Code generated successfully', 'ar': 'تم إنشاء الرمز بنجاح'});
  String get codeCopied => _t({'fr': 'Code copié', 'en': 'Code copied', 'ar': 'تم نسخ الرمز'});

  // Carnet chaleureux
  String get goodMorning => _t({'fr': 'Bonjour', 'en': 'Good morning', 'ar': 'صباح الخير'});
  String get goodAfternoon => _t({'fr': 'Bon après-midi', 'en': 'Good afternoon', 'ar': 'طاب مساؤك'});
  String get goodEvening => _t({'fr': 'Bonsoir', 'en': 'Good evening', 'ar': 'مساء الخير'});
  String get yourNotebook => _t({'fr': 'Votre carnet', 'en': 'Your notebook', 'ar': 'دفترك'});
  String get library => _t({'fr': 'Bibliothèque', 'en': 'Library', 'ar': 'المكتبة'});
  String get yourActivity => _t({'fr': 'Votre activité', 'en': 'Your activity', 'ar': 'نشاطك'});
  String get quickActions => _t({'fr': 'Actions rapides', 'en': 'Quick actions', 'ar': 'إجراءات سريعة'});
  String get thisMonth => _t({'fr': 'Ce mois', 'en': 'This month', 'ar': 'هذا الشهر'});
  String get category => _t({'fr': 'Catégorie', 'en': 'Category', 'ar': 'الفئة'});
  String get expensesByCategory => _t({'fr': 'Dépenses par catégorie', 'en': 'Spending by category', 'ar': 'المصروفات حسب الفئة'});
  String get searchLedger => _t({'fr': 'Rechercher un cahier…', 'en': 'Search a ledger…', 'ar': 'ابحث عن دفتر…'});
  String get searchEntry => _t({'fr': 'Rechercher une écriture…', 'en': 'Search an entry…', 'ar': 'ابحث عن قيد…'});
  String get noSearchResults => _t({'fr': 'Aucun résultat', 'en': 'No results', 'ar': 'لا توجد نتائج'});
  String get today => _t({'fr': "Aujourd'hui", 'en': 'Today', 'ar': 'اليوم'});
  String get yesterday => _t({'fr': 'Hier', 'en': 'Yesterday', 'ar': 'أمس'});
  String get monthlyBudget => _t({'fr': 'Budget mensuel', 'en': 'Monthly budget', 'ar': 'الميزانية الشهرية'});
  String get updatedToday => _t({'fr': "Mis à jour aujourd'hui", 'en': 'Updated today', 'ar': 'تم التحديث اليوم'});
  String get allFilter => _t({'fr': 'Tout', 'en': 'All', 'ar': 'الكل'});
  String get noBudget => _t({'fr': 'Sans budget', 'en': 'No budget', 'ar': 'بدون ميزانية'});
  String get active => _t({'fr': 'actives', 'en': 'active', 'ar': 'نشطة'});
  String get never => _t({'fr': 'Jamais', 'en': 'Never', 'ar': 'أبدًا'});
  String get authTitleLead => _t({'fr': 'Vos cahiers,', 'en': 'Your ledgers,', 'ar': 'دفاترك،'});
  String get authTitleAccent => _t({'fr': 'toujours en ordre.', 'en': 'always in order.', 'ar': 'دائمًا مرتبة.'});
  String get authSubtitle => _t({'fr': 'Connectez-vous pour retrouver vos comptes, vos budgets et vos écritures.', 'en': 'Sign in to find your accounts, budgets and entries.', 'ar': 'سجّل الدخول للعثور على حساباتك وميزانياتك وقيودك.'});
  String get registerSubtitle => _t({'fr': 'Créez un compte pour protéger vos cahiers, budgets et écritures.', 'en': 'Create an account to protect your ledgers, budgets and entries.', 'ar': 'أنشئ حسابًا لحماية دفاترك وميزانياتك وقيودك.'});
  String get identifierHint => _t({'fr': 'Nom, téléphone ou email', 'en': 'Name, phone or email', 'ar': 'الاسم أو الهاتف أو البريد'});
  String get localDataNote => _t({'fr': 'Vos données restent sur cet appareil. Aucun compte n’est nécessaire.', 'en': 'Your data stays on this device. No account needed.', 'ar': 'تبقى بياناتك على هذا الجهاز. لا حاجة إلى حساب.'});
  String get showPassword => _t({'fr': 'Afficher le mot de passe', 'en': 'Show password', 'ar': 'إظهار كلمة المرور'});
  String get hidePassword => _t({'fr': 'Masquer le mot de passe', 'en': 'Hide password', 'ar': 'إخفاء كلمة المرور'});

  String weekdayName(int weekday) {
    const fr = [
      'lundi', 'mardi', 'mercredi', 'jeudi',
      'vendredi', 'samedi', 'dimanche',
    ];
    const en = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday',
      'Friday', 'Saturday', 'Sunday',
    ];
    const ar = [
      'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس',
      'الجمعة', 'السبت', 'الأحد',
    ];
    final list = switch (locale.languageCode) {
      'en' => en,
      'ar' => ar,
      _ => fr,
    };
    final index = weekday.clamp(1, 7) - 1;
    return list[index];
  }

  String monthName(int month) {
    const fr = [
      'janvier', 'février', 'mars', 'avril', 'mai', 'juin',
      'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre',
    ];
    const en = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    const ar = [
      'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
    ];
    final list = switch (locale.languageCode) {
      'en' => en,
      'ar' => ar,
      _ => fr,
    };
    final index = month.clamp(1, 12) - 1;
    return list[index];
  }

  String shortMonthName(int month) {
    const fr = [
      'janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin',
      'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.',
    ];
    const en = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final list = switch (locale.languageCode) {
      'ar' => null,
      'en' => en,
      _ => fr,
    };
    final index = month.clamp(1, 12) - 1;
    return list?[index] ?? monthName(month);
  }

  String get lastFiveMonths => _t({
        'fr': 'Flux des 5 derniers mois',
        'en': 'Last 5 months',
        'ar': 'تدفق آخر 5 أشهر',
      });
  String get total => _t({'fr': 'Total', 'en': 'Total', 'ar': 'المجموع'});
  String get chooseOne => _t({'fr': 'Choisir une seule', 'en': 'Choose one', 'ar': 'اختر واحدة'});
  String get tapToEnterAmount => _t({
        'fr': 'Touchez pour saisir le montant',
        'en': 'Tap to enter the amount',
        'ar': 'اضغط لإدخال المبلغ',
      });
  String get repeat => _t({'fr': 'Répéter', 'en': 'Repeat', 'ar': 'تكرار'});
  String get preview => _t({'fr': 'Aperçu', 'en': 'Preview', 'ar': 'معاينة'});
  String get yourSpace => _t({'fr': 'Votre espace', 'en': 'Your space', 'ar': 'مساحتك'});
  String get region => _t({'fr': 'Région', 'en': 'Region', 'ar': 'المنطقة'});
  String get recurringHint => _t({
        'fr': 'Retrouvez ici les écritures qui se répètent et gérez leurs échéances.',
        'en': 'Find repeating entries here and manage their due dates.',
        'ar': 'اعثر هنا على القيود المتكررة وأدر مواعيدها.',
      });
  String get themeHint => _t({
        'fr': "Choisissez l'ambiance du carnet.",
        'en': 'Choose the notebook mood.',
        'ar': 'اختر أجواء الدفتر.',
      });
  String get aboutDescription => _t({
        'fr': 'Votre carnet comptable personnel, simple et chaleureux, '
            'pour suivre vos revenus et dépenses au quotidien.',
        'en': 'Your personal accounting notebook, simple and warm, '
            'to track your income and expenses every day.',
        'ar': 'دفتر محاسبتك الشخصي، بسيط ودافئ، '
            'لمتابعة دخلك ومصروفاتك يوميًا.',
      });
  String get aboutLocalFirst => _t({
        'fr': 'Vos données restent sur cet appareil. Aucune connexion '
            'internet requise pour tenir vos comptes.',
        'en': 'Your data stays on this device. No internet connection '
            'is required to keep your books.',
        'ar': 'تبقى بياناتك على هذا الجهاز. لا حاجة لاتصال بالإنترنت '
            'لإدارة حساباتك.',
      });
  String get coverHint => _t({
        'fr': 'Choisissez la couverture de votre carnet.',
        'en': 'Choose your notebook cover.',
        'ar': 'اختر غلاف دفترك.',
      });
  String get noDescription => _t({
        'fr': 'Aucune description',
        'en': 'No description',
        'ar': 'بدون وصف',
      });

  // Couvertures de cahier
  String get coverColorTerracotta =>
      _t({'fr': 'Terracotta', 'en': 'Terracotta', 'ar': 'طيني'});
  String get coverColorForest =>
      _t({'fr': 'Forêt', 'en': 'Forest', 'ar': 'أخضر غامق'});
  String get coverColorOchre =>
      _t({'fr': 'Ocre', 'en': 'Ochre', 'ar': 'مغرة'});
  String get coverColorBrick =>
      _t({'fr': 'Brique', 'en': 'Brick', 'ar': 'طوبي'});
  String get coverColorPlum =>
      _t({'fr': 'Prune', 'en': 'Plum', 'ar': 'برقوقي'});
  String get coverColorSage =>
      _t({'fr': 'Sauge', 'en': 'Sage', 'ar': 'مريمية'});
  String get coverColorInk =>
      _t({'fr': 'Encre', 'en': 'Ink', 'ar': 'حِبري'});

  // Notifications des écritures récurrentes
  String get recurringIncomeNotification => _t({
        'fr': 'Revenu récurrent',
        'en': 'Recurring income',
        'ar': 'دخل متكرر',
      });
  String get recurringExpenseNotification => _t({
        'fr': 'Dépense récurrente',
        'en': 'Recurring expense',
        'ar': 'مصروف متكرر',
      });
  String get recurringEntryNotification => _t({
        'fr': 'Écriture récurrente',
        'en': 'Recurring entry',
        'ar': 'قيد متكرر',
      });
  String get notificationChannel => recurringEntries;
  String get notificationChannelDescription => _t({
        'fr': 'Rappels pour les écritures récurrentes',
        'en': 'Reminders for recurring entries',
        'ar': 'تذكيرات بالقيود المتكررة',
      });

  // Navigation
  String get navigationError => _t({
        'fr': 'Erreur de navigation',
        'en': 'Navigation error',
        'ar': 'خطأ في التنقل',
      });
  String get missingNavigationParams => _t({
        'fr': 'Paramètre de navigation manquant',
        'en': 'Missing navigation parameter',
        'ar': 'معامل التنقل مفقود',
      });
}
