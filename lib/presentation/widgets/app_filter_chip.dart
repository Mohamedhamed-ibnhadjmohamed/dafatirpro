import 'package:flutter/material.dart';

import '../../core/app_theme.dart';

/// Filtre compact et accessible, dans l'esprit des onglets d'un carnet.
class AppFilterChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final String selected;
  final ValueChanged<String> onChanged;

  const AppFilterChip({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final active = selected == value;
    final foreground = active ? palette.paper : palette.ink2;

    return Padding(
      padding: const EdgeInsets.only(right: 7),
      child: Material(
        color: active ? palette.ink : palette.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(99),
          side: BorderSide(color: active ? palette.ink : palette.rule),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onChanged(value),
          child: SizedBox(
            height: 38,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 13),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!active && color != Colors.transparent) ...[
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    label,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: foreground,
                      fontSize: 11.5,
                      fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
