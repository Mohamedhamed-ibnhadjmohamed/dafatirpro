import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../l10n/app_localizations.dart';

class BudgetBar extends StatelessWidget {
  final double expense;
  final double budget;
  final String currency;
  final bool light;

  const BudgetBar({
    super.key,
    required this.expense,
    required this.budget,
    required this.currency,
    this.light = true,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ratio = budget > 0 ? (expense / budget).clamp(0.0, 1.0) : 0.0;
    final overBudget = expense > budget;
    final textColor = light ? Colors.white70 : null;
    final valueColor = overBudget ? AppColors.danger : AppColors.success;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 8,
                  backgroundColor: light ? Colors.white.withValues(alpha: 0.25) : null,
                  valueColor: AlwaysStoppedAnimation(valueColor),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              '${(ratio * 100).toStringAsFixed(0)}%',
              style: TextStyle(color: textColor ?? Colors.grey, fontSize: 12),
            ),
          ],
        ),
        Text(
          '${l10n.budget}: ${budget.toStringAsFixed(2)} $currency',
          style: TextStyle(color: textColor?.withValues(alpha: 0.85) ?? Colors.grey, fontSize: 11),
        ),
      ],
    );
  }
}
