import 'package:flutter/material.dart';

import '../../core/app_theme.dart';

/// En-tête d'écran du carnet : surtitre, titre serif et actions rondes.
class PageHeader extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final EdgeInsetsGeometry padding;

  const PageHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.padding = const EdgeInsets.fromLTRB(20, 10, 20, 18),
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (eyebrow.isNotEmpty)
                  Text(
                    eyebrow.toUpperCase(),
                    style: text.labelMedium?.copyWith(
                      color: palette.ink3,
                      fontSize: 10,
                      letterSpacing: 1.5,
                    ),
                  ),
                if (eyebrow.isNotEmpty) const SizedBox(height: 7),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.headlineMedium,
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 7),
                  Text(
                    subtitle!,
                    style: text.bodyMedium?.copyWith(
                      color: palette.ink2,
                      height: 1.45,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (actions.isNotEmpty) ...[
            const SizedBox(width: 12),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < actions.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  actions[i],
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Bouton d'action rond et discret des en-têtes.
class HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final String? tooltip;
  final bool emphasized;
  final bool showDot;

  const HeaderIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.tooltip,
    this.emphasized = false,
    this.showDot = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final background = emphasized ? palette.ink : palette.card;
    final foreground = emphasized ? palette.paper : palette.ink2;

    final button = Material(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: emphasized ? palette.ink : palette.rule),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, size: 20, color: foreground),
              if (showDot)
                Positioned(
                  top: 11,
                  right: 11,
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: emphasized ? palette.accentSoft : palette.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}

/// Titre de section avec action facultative.
class SectionHeading extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  const SectionHeading({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.trailing,
    this.padding = const EdgeInsets.fromLTRB(20, 24, 20, 12),
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleLarge),
          ),
          ?trailing,
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: palette.accent,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                minimumSize: const Size(0, 36),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(actionLabel!),
                  const SizedBox(width: 2),
                  const Icon(Icons.chevron_right_rounded, size: 16),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Carte de base : filet d'un pixel, fond papier, aucune ombre.
class CarnetCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;
  final VoidCallback? onTap;
  final double radius;

  const CarnetCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.borderColor,
    this.onTap,
    this.radius = 18,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final borderRadius = BorderRadius.circular(radius);

    return Material(
      color: color ?? palette.card,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius,
        side: BorderSide(color: borderColor ?? palette.rule),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        customBorder: RoundedRectangleBorder(borderRadius: borderRadius),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Groupe de lignes séparées par des filets, comme un carnet relié.
class CarnetGroup extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsetsGeometry? padding;

  const CarnetGroup({super.key, required this.children, this.padding});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.rule),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: padding ?? EdgeInsets.zero,
        child: Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0)
                Divider(
                  height: 1,
                  thickness: 1,
                  indent: 16,
                  endIndent: 16,
                  color: palette.rule,
                ),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

/// Pictogramme carré teinté, socle de la reconnaissance visuelle.
class IconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color? background;
  final double size;
  final double iconSize;

  const IconBadge({
    super.key,
    required this.icon,
    required this.color,
    this.background,
    this.size = 40,
    this.iconSize = 19,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background ?? color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(size * 0.32),
        border: Border.all(color: color.withValues(alpha: 0.16)),
      ),
      child: Icon(icon, size: iconSize, color: color),
    );
  }
}

/// Petite étiquette d'état (revenu, dépense, données locales, etc.).
class StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;
  final bool filled;

  const StatusPill({
    super.key,
    required this.label,
    required this.color,
    this.icon,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final foreground = filled ? palette.onAccent : color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: filled ? color : color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: filled ? color : color.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: foreground),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: foreground,
              fontSize: 10,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

/// Tuile d'action rapide de l'accueil.
class QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool primary;

  const QuickActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.primary = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final background = primary ? palette.ink : palette.card;
    final foreground = primary ? palette.paper : palette.ink;
    final iconColor = primary ? palette.accentSoft : palette.accent;

    return Material(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
        side: BorderSide(color: primary ? palette.ink : palette.rule),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: primary
                      ? palette.paper.withValues(alpha: 0.12)
                      : palette.accentSoft,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, size: 18, color: iconColor),
              ),
              const SizedBox(height: 16),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: foreground,
                  fontSize: 11.5,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Avatar d'initiales, dans l'esprit d'un ex-libris.
class InitialsAvatar extends StatelessWidget {
  final String name;
  final double size;

  const InitialsAvatar({super.key, required this.name, this.size = 46});

  String get _initials {
    final cleaned = name.trim();
    if (cleaned.isEmpty) return 'DP';
    final parts = cleaned.split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final letters = parts.take(2).map((p) => p.substring(0, 1)).join();
    return letters.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: palette.ochreSoft,
        shape: BoxShape.circle,
        border: Border.all(color: palette.ruleStrong),
      ),
      child: Text(
        _initials,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: palette.accentInk,
          fontSize: size * 0.32,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Marque Dafatir : carré terracotta, livre ouvert et point de couture.
class BrandMark extends StatelessWidget {
  final double size;

  const BrandMark({super.key, this.size = 42});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: palette.accent,
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(
        Icons.menu_book_rounded,
        color: palette.onAccent,
        size: size * 0.52,
      ),
    );
  }
}

/// Petite étiquette « PRO » du logo.
class ProBadge extends StatelessWidget {
  const ProBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: palette.accentSoft,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        'PRO',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: palette.accentInk,
          fontSize: 10,
          letterSpacing: 1.3,
        ),
      ),
    );
  }
}

/// Ligne de menu plate, destinée à être placée dans un [CarnetGroup].
class CarnetMenuRow extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String label;
  final String? value;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool destructive;

  const CarnetMenuRow({
    super.key,
    required this.icon,
    required this.label,
    this.iconColor,
    this.value,
    this.onTap,
    this.trailing,
    this.destructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = destructive ? palette.brick : (iconColor ?? palette.ink2);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            IconBadge(icon: icon, color: color, size: 34, iconSize: 17),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: destructive ? palette.brick : palette.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (value != null)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Text(
                  value!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: palette.ink3,
                    fontSize: 11.5,
                  ),
                ),
              ),
            ?trailing,
            if (onTap != null && trailing == null) ...[
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: destructive
                    ? palette.brick.withValues(alpha: 0.6)
                    : palette.ink3,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Espace réservé au-dessus de la navigation basse.
class BottomBarSpacer extends StatelessWidget {
  final double height;

  const BottomBarSpacer({super.key, this.height = 96});

  @override
  Widget build(BuildContext context) => SizedBox(height: height);
}

/// Affiche une feuille d'options depuis le bas de l'écran.
///
/// La feuille est toujours ouverte sur le navigateur racine pour couvrir la
/// barre de navigation du shell. Les actions qu'elle contient doivent donc la
/// fermer avec [popCarnetSheet].
Future<T?> showCarnetSheet<T>(
  BuildContext context, {
  required Widget child,
  bool isScrollControlled = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    useSafeArea: true,
    useRootNavigator: true,
    builder: (_) => child,
  );
}

/// Ferme une feuille ouverte par [showCarnetSheet], même lorsque son contenu
/// a été construit depuis un écran imbriqué dans le shell.
void popCarnetSheet<T>(BuildContext context, [T? result]) {
  Navigator.of(context, rootNavigator: true).pop(result);
}
