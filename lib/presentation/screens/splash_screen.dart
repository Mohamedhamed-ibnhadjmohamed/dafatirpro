import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_theme.dart';
import '../../core/session_manager.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/carnet_ui.dart';

/// Écran de démarrage animé affiché au lancement de l'application.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

/// État interne de l'écran de démarrage avec animation.
class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // Animation de 3 secondes, puis redirection vers l'accueil si une
    // session existe (compte ou mode local), sinon vers /login.
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          context.go(
            SessionManager.instance.hasActiveSession ? '/home' : '/login',
          );
        }
      });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: palette.paper,
      body: SafeArea(
        child: Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final reveal = (_controller.value * 4).clamp(0.0, 1.0);
              return Opacity(
                opacity: reveal,
                child: Transform.translate(
                  offset: Offset(0, 10 * (1 - reveal)),
                  child: child,
                ),
              );
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Semantics(
                  label: l10n.splashTitle,
                  image: true,
                  child: const BrandMark(size: 88),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Dafatir',
                      style: text.displaySmall?.copyWith(
                        fontSize: 36,
                        letterSpacing: -1.2,
                      ),
                    ),
                    const SizedBox(width: 7),
                    const ProBadge(),
                  ],
                ),
                const SizedBox(height: 7),
                Text(
                  l10n.splashSubtitle,
                  textAlign: TextAlign.center,
                  style: text.bodyMedium?.copyWith(
                    color: palette.ink3,
                    fontSize: 12.5,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 44),
                SizedBox(
                  width: 160,
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) => ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: _controller.value,
                        minHeight: 4,
                        backgroundColor: palette.paperDeep,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(palette.accent),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
