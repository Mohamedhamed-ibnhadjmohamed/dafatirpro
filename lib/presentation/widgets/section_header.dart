import 'package:flutter/material.dart';

class SectionHeader extends StatelessWidget {
  final String label;
  final Color color;
  const SectionHeader({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(label, style: TextStyle(
        color: color.withValues(alpha: 0.7),
        fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 0.5,
      )),
    );
  }
}
