import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/app_theme.dart';
import 'core/session_manager.dart';
import 'core/session_provider.dart';
import 'core/theme_provider.dart';
import 'core/locale_provider.dart';
import 'core/currency_provider.dart';
import 'core/country_provider.dart';
import 'core/pro_manager.dart';
import 'core/pro_provider.dart';
import 'core/router.dart';
import 'l10n/app_localizations.dart';
import 'core/logger_service.dart';
import 'data/repositories/user_repository.dart';
import 'data/services/notification_service.dart';

/// Point d'entrée de l'application. Initialise le binding Flutter,
/// les services (session, notifications) et les providers (thème, locale, devise),
/// puis injecte ces dépendances dans l'arbre widget avant de lancer l'application.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SessionManager.instance.init();
  // En mode local, on garantit que le profil interne existe toujours
  // (par exemple après la restauration d'une sauvegarde).
  if (SessionManager.instance.isGuest) {
    try {
      final localUserId = await UserRepository().ensureLocalUser();
      await SessionManager.instance.updateGuestUserId(localUserId);
    } catch (e, st) {
      LoggerService.instance.error('guest profile init failed', tag: 'main', error: e, stackTrace: st);
    }
  }
  await NotificationService.instance.init();
  await NotificationService.instance.syncRecurringEntries();
  final theme = ThemeProvider(SessionManager.instance);
  await theme.load();
  final locale = LocaleProvider(SessionManager.instance);
  await locale.load();
  final currency = CurrencyProvider(SessionManager.instance);
  await currency.load();
  final country = CountryProvider(SessionManager.instance);
  await country.load();
  await ProManager.instance.init();
  final proProvider = ProProvider(ProManager.instance);
  final sessionProvider = SessionProvider(SessionManager.instance);
  // Injection des providers dans l'arbre widget via MultiProvider
  runApp(
    MultiProvider(
      providers: [
        Provider.value(value: SessionManager.instance),
        ChangeNotifierProvider.value(value: sessionProvider),
        ChangeNotifierProvider.value(value: theme),
        ChangeNotifierProvider.value(value: locale),
        ChangeNotifierProvider.value(value: currency),
        ChangeNotifierProvider.value(value: country),
        ChangeNotifierProvider.value(value: proProvider),
      ],
      child: const DafatirProApp(),
    ),
  );
}

/// Widget racine de l'application DafatirPro.
/// Utilise un seul GoRouter avec ShellRoute + refreshListenable pour la navigation.
class DafatirProApp extends StatefulWidget {
  const DafatirProApp({super.key});

  @override
  State<DafatirProApp> createState() => _DafatirProAppState();
}

class _DafatirProAppState extends State<DafatirProApp> {
  /// Le routeur doit survivre aux changements de thème, de langue, de devise, etc.
  late final _router = createRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<ThemeProvider>().mode;
    final locale = context.watch<LocaleProvider>().locale;
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      locale: locale,
      title: 'DafatirPro / دفاتر برو',
      routerConfig: _router,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      localeResolutionCallback: (locale, supported) {
        if (locale == null) return const Locale('fr');
        for (final l in supported) {
          if (l.languageCode == locale.languageCode) return locale;
        }
        return const Locale('fr');
      },
    );
  }
}
