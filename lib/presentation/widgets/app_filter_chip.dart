import 'package:flutter/material.dart';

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
    final active = selected == value;
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label, style: TextStyle(fontSize: 12, color: active ? Colors.white : cs.onSurface)),
        selected: active,
        onSelected: (_) => onChanged(value),
        selectedColor: color,
        checkmarkColor: Colors.white,
        backgroundColor: cs.surface,
        side: BorderSide.none,
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}
