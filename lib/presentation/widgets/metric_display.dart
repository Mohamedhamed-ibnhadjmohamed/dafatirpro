import 'package:flutter/material.dart';

class MetricDisplay extends StatelessWidget {
  final String label;
  final double value;
  final String currency;
  final Color color;
  final IconData? icon;
  final bool showIconContainer;
  final double valueFontSize;
  final double labelFontSize;
  final Color? textColor;

  const MetricDisplay({
    super.key,
    required this.label,
    required this.value,
    required this.currency,
    required this.color,
    this.icon,
    this.showIconContainer = false,
    this.valueFontSize = 14,
    this.labelFontSize = 11,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveTextColor = textColor ?? Colors.white;
    return Row(
      children: [
        if (icon != null)
          showIconContainer
              ? Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 16),
                )
              : Icon(icon, color: color, size: 16),
        if (icon != null) SizedBox(width: icon != null && showIconContainer ? 8 : 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: effectiveTextColor.withValues(alpha: 0.7), fontSize: labelFontSize)),
            Text(
              '${value.toStringAsFixed(2)} $currency',
              style: TextStyle(color: color, fontSize: valueFontSize, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ],
    );
  }
}
