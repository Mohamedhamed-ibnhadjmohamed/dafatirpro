import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../presentation/screens/splash_screen.dart';
import '../presentation/screens/onboarding_screen.dart';
import '../presentation/screens/login_screen.dart';
import '../presentation/screens/register_screen.dart';
import '../presentation/screens/main_shell.dart';
import '../presentation/screens/dashboard_screen.dart';
import '../presentation/screens/ledgers_screen.dart';
import '../presentation/screens/analytics_screen.dart';
import '../presentation/screens/profile_screen.dart';
import '../presentation/screens/settings_screen.dart';
import '../presentation/screens/ledger_detail_screen.dart';
import '../presentation/screens/add_entry_screen.dart';
import '../presentation/screens/add_ledger_screen.dart';
import '../presentation/screens/recurring_entries_screen.dart';
import '../presentation/screens/country_picker_screen.dart';
import '../presentation/screens/currency_picker_screen.dart';
import '../data/models/entry.dart';
import '../data/models/ledger.dart';
import '../l10n/app_localizations.dart';
import 'session_manager.dart';

/// Routeur unique GoRouter avec ShellRoute (pas de StatefulShellRoute).
/// refreshListenable + redirect pour gérer la connexion/déconnexion sans navigation manuelle.
GoRouter createRouter() {
  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: SessionManager.instance.sessionNotifier,
    redirect: (context, state) {
      final location = state.matchedLocation;
      final manager = SessionManager.instance;

      if (location == '/splash') return null;

      if (!manager.isOnboardingDone && location != '/onboarding') {
        return '/onboarding';
      }

      // Compte connecté : les écrans d'authentification ne servent plus à rien.
      if (manager.isLoggedIn) {
        if (location == '/login' || location == '/register') {
          return '/home';
        }
        return null;
      }

      // Mode local : l'application est accessible, et les écrans de
      // connexion/inscription restent disponibles pour créer un compte.
      if (manager.isGuest) {
        return null;
      }

      final protectedPrefixes = ['/home', '/ledgers', '/statistics', '/profile', '/settings', '/recurring-entries', '/ledger-detail', '/add-entry', '/add-ledger', '/country-picker', '/currency-picker'];
      if (protectedPrefixes.any(location.startsWith)) {
        return '/login';
      }

      return null;
    },
    routes: [
      // Routes auth (pas de shell)
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),

      // Routes connectées (shell avec barre de navigation)
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(path: '/home', builder: (_, _) => const DashboardScreen()),
          GoRoute(path: '/ledgers', builder: (_, _) => const LedgersScreen()),
          GoRoute(path: '/statistics', builder: (_, _) => const AnalyticsScreen()),
          GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
        ],
      ),

      // Routes secondaires : plein écran, sans barre de navigation.
      GoRoute(path: '/settings', pageBuilder: (_, state) => _slideTransition(const SettingsScreen())),
      GoRoute(path: '/recurring-entries', pageBuilder: (_, state) => _slideTransition(const RecurringEntriesScreen())),
      GoRoute(path: '/ledger-detail', pageBuilder: (_, state) {
        final ledger = state.extra;
        if (ledger is! Ledger) return _slideTransition(const _MissingExtra());
        return _slideTransition(LedgerDetailScreen(ledger: ledger));
      }),
      GoRoute(
        path: '/add-entry',
        pageBuilder: (_, state) {
          final args = state.extra;
          if (args is! Map<String, dynamic>) return _slideTransition(const _MissingExtra());
          return _slideTransition(AddEntryScreen(ledgerId: args['ledgerId'] as int, entry: args['entry'] as Entry?));
        },
      ),
      GoRoute(
        path: '/add-ledger',
        pageBuilder: (_, state) {
          final args = state.extra;
          if (args is! Map<String, dynamic>) return _slideTransition(const _MissingExtra());
          return _slideTransition(AddLedgerScreen(ledger: args['ledger'] as Ledger?));
        },
      ),
      GoRoute(path: '/country-picker', pageBuilder: (_, state) => _slideTransition(const CountryPickerScreen())),
      GoRoute(path: '/currency-picker', pageBuilder: (_, state) => _slideTransition(const CurrencyPickerScreen())),
    ],
  );
}

class _MissingExtra extends StatelessWidget {
  const _MissingExtra();
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navigationError)),
      body: Center(child: Text(l10n.missingNavigationParams)),
    );
  }
}

CustomTransitionPage _slideTransition(Widget child) {
  return CustomTransitionPage(
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final begin = const Offset(0.08, 0);
      const curve = Curves.easeOutCubic;
      final tween = Tween(begin: begin, end: Offset.zero).chain(CurveTween(curve: curve));
      return SlideTransition(
        position: animation.drive(tween),
        child: FadeTransition(
          opacity: animation.drive(CurveTween(curve: curve)),
          child: child,
        ),
      );
    },
  );
}
