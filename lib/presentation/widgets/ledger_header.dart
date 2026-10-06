import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/ledger_helpers.dart';
import '../../core/responsive.dart';
import '../../data/models/ledger.dart';
import '../../l10n/app_localizations.dart';
import 'gradient_card.dart';
import 'metric_display.dart';
import 'budget_bar.dart';

class LedgerHeader extends StatelessWidget {
  final Ledger ledger;
  final double balance;
  final double income;
  final double expense;
  final String currency;

  const LedgerHeader({
    super.key,
    required this.ledger,
    required this.balance,
    required this.income,
    required this.expense,
    required this.currency,
  });

  Color get _ledgerColor => parseLedgerColor(ledger.color);

  IconData get _ledgerIcon => ledgerIconMap[ledger.icon] ?? Icons.book;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = _ledgerColor;
    return Hero(
      tag: 'ledger-${ledger.id}',
      child: GradientCard(
        colors: [color, color.withValues(alpha: 0.6)],
        padding: EdgeInsets.all(isTablet(context) ? 28 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(_ledgerIcon, color: Colors.white, size: 26),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ledger.name, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    if (ledger.description != null && ledger.description!.isNotEmpty)
                      Text(ledger.description!, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${balance >= 0 ? '+' : ''}${balance.toStringAsFixed(2)} $currency',
                style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
              ),
            ),
            if (ledger.budget != null && ledger.budget! > 0) ...[
              const SizedBox(height: 10),
              BudgetBar(expense: expense, budget: ledger.budget!, currency: currency),
            ],
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                MetricDisplay(label: l10n.incomes, value: income, currency: currency, color: AppColors.success, icon: Icons.arrow_upward_rounded),
                MetricDisplay(label: l10n.expenses, value: expense, currency: currency, color: AppColors.danger, icon: Icons.arrow_downward_rounded),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
