import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../l10n/app_localizations.dart';

class EmptyState extends StatelessWidget {
  final IconData icon;
  final double iconSize;
  final String message;
  final String? subtitle;
  final double paddingTop;
  final VoidCallback? onRetry;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData? actionIcon;

  const EmptyState({
    super.key,
    required this.icon,
    this.iconSize = 56,
    required this.message,
    this.subtitle,
    this.paddingTop = 40,
    this.onRetry,
    this.actionLabel,
    this.onAction,
    this.actionIcon,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final label = actionLabel ?? (onRetry != null ? l10n.retry : null);
    final callback = onAction ?? onRetry;

    return Padding(
      padding: EdgeInsets.only(top: paddingTop, left: 24, right: 24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 94,
              height: 94,
              decoration: BoxDecoration(
                color: palette.card,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: palette.rule),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: iconSize.clamp(28, 40),
                    color: palette.accent,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: 30,
                    height: 2,
                    decoration: BoxDecoration(
                      color: palette.accent.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              message,
              textAlign: TextAlign.center,
              style: text.titleLarge?.copyWith(fontSize: 19),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(
                  color: palette.ink2,
                  fontSize: 12.5,
                  height: 1.5,
                ),
              ),
            ],
            if (callback != null && label != null) ...[
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: callback,
                icon: Icon(actionIcon ?? Icons.add_rounded, size: 18),
                label: Text(label),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
