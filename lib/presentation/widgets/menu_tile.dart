import 'package:flutter/material.dart';
import '../../core/app_theme.dart';

class MenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Widget? trailing;
  final ColorScheme cs;
  final Color? iconColor;
  final Color? labelColor;

  const MenuTile({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
    this.trailing,
    required this.cs,
    this.iconColor,
    this.labelColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: cs.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(icon, color: iconColor ?? cs.onSurface.withValues(alpha: 0.6), size: 22),
              const SizedBox(width: 14),
              Expanded(
                child: Text(label, style: TextStyle(color: labelColor ?? cs.onSurface, fontSize: 15, fontWeight: FontWeight.w500)),
              ),
              ?trailing,
              Icon(
                Directionality.of(context) == TextDirection.rtl ? Icons.chevron_left : Icons.chevron_right,
                color: cs.onSurface.withValues(alpha: 0.3), size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
