import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/formatters.dart';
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
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final ratio = budget > 0 ? (expense / budget).clamp(0.0, 1.0) : 0.0;
    final overBudget = expense > budget;
    final valueColor = overBudget ? palette.brick : palette.forest;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.monthlyBudget,
                style: text.bodySmall?.copyWith(
                  color: palette.ink2,
                  fontSize: 10.5,
                ),
              ),
            ),
            Text(
              '${(ratio * 100).toStringAsFixed(0)}% · '
              '${formatMoney(expense)} / ${formatMoney(budget)} $currency',
              style: text.labelSmall?.copyWith(
                color: overBudget ? palette.brick : palette.ink2,
                fontSize: 10,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 6,
            backgroundColor: palette.paperDeep,
            valueColor: AlwaysStoppedAnimation(valueColor),
          ),
        ),
      ],
    );
  }
}
