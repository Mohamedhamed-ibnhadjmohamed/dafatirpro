import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../core/ledger_helpers.dart';
import '../../data/models/ledger.dart';
import '../../l10n/app_localizations.dart';
import 'budget_bar.dart';
import 'carnet_ui.dart';

class LedgerHeader extends StatefulWidget {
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

  @override
  State<LedgerHeader> createState() => _LedgerHeaderState();
}

class _LedgerHeaderState extends State<LedgerHeader> {
  bool _hidden = false;

  Color get _ledgerColor => parseLedgerColor(widget.ledger.color);

  IconData get _ledgerIcon => ledgerIconMap[widget.ledger.icon] ?? Icons.book_outlined;

  String _amount(double value) => _hidden ? '••••••' : formatMoney(value);

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final ledger = widget.ledger;
    final color = _ledgerColor;

    return Hero(
      tag: 'ledger-${ledger.id}',
      child: Container(
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: color.withValues(alpha: 0.32)),
        ),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 4, color: color),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 17),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconBadge(
                            icon: _ledgerIcon,
                            color: color,
                            size: 40,
                            iconSize: 19,
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ledger.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: text.titleSmall?.copyWith(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  ledger.description?.trim().isNotEmpty == true
                                      ? ledger.description!
                                      : l10n.updatedToday,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: text.bodySmall?.copyWith(
                                    color: palette.ink3,
                                    fontSize: 10.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              setState(() => _hidden = !_hidden);
                            },
                            borderRadius: BorderRadius.circular(20),
                            child: Padding(
                              padding: const EdgeInsets.all(6),
                              child: Icon(
                                _hidden
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                size: 18,
                                color: palette.ink3,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.totalBalance.toUpperCase(),
                        style: text.labelSmall?.copyWith(
                          color: palette.ink3,
                          fontSize: 10,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 5),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              _amount(widget.balance),
                              style: text.displaySmall?.copyWith(
                                color: widget.balance >= 0
                                    ? palette.ink
                                    : palette.brick,
                                fontSize: 31,
                              ),
                            ),
                            const SizedBox(width: 7),
                            Text(
                              widget.currency,
                              style: text.labelLarge?.copyWith(
                                color: palette.ink3,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 13),
                      Row(
                        children: [
                          Expanded(
                            child: _HeroMetric(
                              label: l10n.incomes,
                              value: '${_amount(widget.income)} ${widget.currency}',
                              color: palette.forest,
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 28,
                            margin: const EdgeInsets.symmetric(horizontal: 12),
                            color: palette.rule,
                          ),
                          Expanded(
                            child: _HeroMetric(
                              label: l10n.expenses,
                              value: '${_amount(widget.expense)} ${widget.currency}',
                              color: palette.brick,
                            ),
                          ),
                        ],
                      ),
                      if (ledger.budget != null && ledger.budget! > 0) ...[
                        const SizedBox(height: 15),
                        Divider(color: palette.rule, height: 1),
                        const SizedBox(height: 12),
                        BudgetBar(
                          expense: widget.expense,
                          budget: ledger.budget!,
                          currency: widget.currency,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _HeroMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: context.palette.ink3,
            fontSize: 10,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
