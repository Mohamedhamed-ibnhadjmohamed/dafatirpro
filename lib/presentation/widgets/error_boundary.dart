import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../l10n/app_localizations.dart';
import 'carnet_ui.dart';

/// Widget qui capture les erreurs de build dans son sous-arbre.
/// Affiche une UI de secours au lieu de laisser l'application planter.
class ErrorBoundary extends StatefulWidget {
  final Widget child;
  final Widget? fallback;

  const ErrorBoundary({super.key, required this.child, this.fallback});

  @override
  State<ErrorBoundary> createState() => _ErrorBoundaryState();
}

class _ErrorBoundaryState extends State<ErrorBoundary> {
  bool _hasError = false;
  void Function(FlutterErrorDetails)? _originalOnError;

  @override
  void initState() {
    super.initState();
    _originalOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      setState(() => _hasError = true);
      _originalOnError?.call(details);
    };
  }

  @override
  void didUpdateWidget(ErrorBoundary oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.child != widget.child) {
      setState(() => _hasError = false);
    }
  }

  @override
  void dispose() {
    FlutterError.onError = _originalOnError;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return widget.fallback ?? _defaultFallback(context);
    }
    return widget.child;
  }

  Widget _defaultFallback(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    return Material(
      color: palette.paper,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconBadge(
                  icon: Icons.error_outline_rounded,
                  color: palette.brick,
                  size: 64,
                  iconSize: 30,
                ),
                const SizedBox(height: 18),
                Text(
                  l10n.unexpectedError,
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.restartApp,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: palette.ink3,
                      ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
