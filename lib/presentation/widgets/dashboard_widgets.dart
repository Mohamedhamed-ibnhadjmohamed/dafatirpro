import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

import '../../core/app_theme.dart';
import '../../core/entry_categories.dart';
import '../../core/formatters.dart';
import '../../core/responsive.dart';
import '../../data/models/entry.dart';
import '../../l10n/app_localizations.dart';
import 'carnet_ui.dart';

class BalanceCard extends StatefulWidget {
  final double totalBalance;
  final double totalIncome;
  final double totalExpense;
  final String currency;

  const BalanceCard({
    super.key,
    required this.totalBalance,
    required this.totalIncome,
    required this.totalExpense,
    required this.currency,
  });

  @override
  State<BalanceCard> createState() => _BalanceCardState();
}

class _BalanceCardState extends State<BalanceCard> {
  bool _hidden = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final isTabletOrWider = isTablet(context) || isDesktop(context);
    final trendUp = widget.totalIncome >= widget.totalExpense;

    String amount(double value) =>
        _hidden ? '••••••' : formatMoney(value);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isTabletOrWider ? 24 : 19),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: palette.rule),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.totalBalance.toUpperCase(),
                  style: text.labelMedium?.copyWith(
                    color: palette.ink3,
                    fontSize: 10,
                    letterSpacing: 1.4,
                  ),
                ),
              ),
              InkWell(
                onTap: () {
                  HapticFeedback.selectionClick();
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
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  amount(widget.totalBalance),
                  style: (isTabletOrWider
                          ? text.displayMedium
                          : text.displaySmall)
                      ?.copyWith(color: palette.ink),
                ),
                const SizedBox(width: 9),
                Text(
                  widget.currency,
                  style: text.labelLarge?.copyWith(
                    color: palette.ink3,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              StatusPill(
                label: l10n.thisMonth,
                icon: trendUp
                    ? Icons.trending_up_rounded
                    : Icons.trending_down_rounded,
                color: trendUp ? palette.forest : palette.brick,
              ),
            ],
          ),
          const SizedBox(height: 18),
          Divider(color: palette.rule, height: 1),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _Metric(
                  label: l10n.incomes,
                  value: amount(widget.totalIncome),
                  currency: widget.currency,
                  icon: Icons.arrow_downward_rounded,
                  color: palette.forest,
                  hidden: _hidden,
                ),
              ),
              Container(
                width: 1,
                height: 38,
                margin: const EdgeInsets.symmetric(horizontal: 14),
                color: palette.rule,
              ),
              Expanded(
                child: _Metric(
                  label: l10n.expenses,
                  value: amount(widget.totalExpense),
                  currency: widget.currency,
                  icon: Icons.arrow_upward_rounded,
                  color: palette.brick,
                  hidden: _hidden,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  final String label;
  final String value;
  final String currency;
  final IconData icon;
  final Color color;
  final bool hidden;

  const _Metric({
    required this.label,
    required this.value,
    required this.currency,
    required this.icon,
    required this.color,
    required this.hidden,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 15, color: color),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.toUpperCase(),
                style: text.labelSmall?.copyWith(
                  color: palette.ink3,
                  fontSize: 10,
                  letterSpacing: 0.9,
                ),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  hidden ? '••••' : '$value $currency',
                  maxLines: 1,
                  style: text.titleSmall?.copyWith(
                    color: color,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class LedgerCard extends StatelessWidget {
  final String title;
  final String? description;
  final double balance;
  final double expense;
  final Color color;
  final IconData icon;
  final double? budget;
  final String currency;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const LedgerCard({
    super.key,
    required this.title,
    this.description,
    required this.balance,
    required this.expense,
    required this.color,
    required this.icon,
    this.budget,
    required this.currency,
    required this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = Theme.of(context).textTheme;
    final isPositive = balance >= 0;
    final budgetRatio = budget != null && budget! > 0
        ? (expense / budget!).clamp(0.0, 1.0)
        : null;
    final overBudget = budget != null && expense > budget!;
    final progressColor = overBudget ? palette.brick : color;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: CarnetCard(
        padding: EdgeInsets.zero,
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 3.5, color: color),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(13, 14, 14, 14),
                  child: Row(
                    children: [
                      IconBadge(
                        icon: icon,
                        color: color,
                        size: 42,
                        iconSize: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                            if (description != null &&
                                description!.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Text(
                                description!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.bodySmall?.copyWith(
                                  color: palette.ink3,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                            if (budgetRatio != null) ...[
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(99),
                                child: LinearProgressIndicator(
                                  value: budgetRatio,
                                  minHeight: 4,
                                  backgroundColor: palette.paperDeep,
                                  valueColor: AlwaysStoppedAnimation(
                                    progressColor,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              formatMoney(balance),
                              style: text.titleLarge?.copyWith(
                                color: isPositive
                                    ? palette.forest
                                    : palette.brick,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            budgetRatio != null
                                ? '${(budgetRatio * 100).toStringAsFixed(0)}%'
                                : currency,
                            style: text.labelSmall?.copyWith(
                              color: overBudget
                                  ? palette.brick
                                  : palette.ink3,
                              fontSize: 10,
                              letterSpacing: 0.4,
                            ),
                          ),
                          if (onEdit != null || onDelete != null) ...[
                            const SizedBox(height: 6),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (onEdit != null)
                                  _MiniAction(
                                    icon: Icons.edit_outlined,
                                    onTap: onEdit!,
                                  ),
                                if (onEdit != null && onDelete != null)
                                  const SizedBox(width: 8),
                                if (onDelete != null)
                                  _MiniAction(
                                    icon: Icons.delete_outline_rounded,
                                    onTap: onDelete!,
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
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

class _MiniAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _MiniAction({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return InkWell(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Icon(icon, color: palette.ink3, size: 17),
      ),
    );
  }
}

class EntryCard extends StatelessWidget {
  final EntryType type;
  final double amount;
  final String? description;
  final String? category;
  final DateTime date;
  final bool isRecurring;
  final RecurrenceFrequency? frequency;
  final String currency;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const EntryCard({
    super.key,
    required this.type,
    required this.amount,
    this.description,
    this.category,
    required this.date,
    this.isRecurring = false,
    this.frequency,
    required this.currency,
    this.onEdit,
    this.onDelete,
  });

  String _dateLabel(AppLocalizations l10n) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return l10n.today;
    if (diff == 1) return l10n.yesterday;
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = Theme.of(context).textTheme;
    final isIncome = type == EntryType.income;
    final amountColor = isIncome ? palette.forest : palette.brick;
    final catDef = EntryCategory.fromKey(category);
    final icon = catDef?.icon ??
        (isIncome
            ? Icons.arrow_downward_rounded
            : Icons.arrow_upward_rounded);
    final iconColor = catDef?.color ?? amountColor;
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final label = catDef?.localizedName(lang) ??
        (isIncome ? l10n.income : l10n.expense);

    final row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      child: Row(
        children: [
          IconBadge(icon: icon, color: iconColor, size: 38, iconSize: 18),
          const SizedBox(width: 11),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onEdit == null
                  ? null
                  : () {
                      HapticFeedback.lightImpact();
                      onEdit!();
                    },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          description?.trim().isNotEmpty == true
                              ? description!
                              : label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      if (isRecurring) ...[
                        const SizedBox(width: 5),
                        Icon(
                          Icons.repeat_rounded,
                          size: 13,
                          color: palette.accent,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$label · ${_dateLabel(l10n)}',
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
          ),
          const SizedBox(width: 8),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onEdit == null
                ? null
                : () {
                    HapticFeedback.lightImpact();
                    onEdit!();
                  },
            child: Text(
              '${isIncome ? '+' : '−'}${formatMoney(amount)} $currency',
              style: text.titleSmall?.copyWith(
                color: amountColor,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    if (onEdit != null || onDelete != null) {
      return Slidable(
        key: ValueKey('${date.microsecondsSinceEpoch}-$amount-$description'),
        endActionPane: ActionPane(
          motion: const BehindMotion(),
          extentRatio: 0.42,
          children: [
            if (onEdit != null)
              SlidableAction(
                onPressed: (_) {
                  HapticFeedback.lightImpact();
                  onEdit!();
                },
                backgroundColor: palette.accent,
                foregroundColor: palette.onAccent,
                icon: Icons.edit_rounded,
                label: l10n.edit,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                ),
              ),
            if (onDelete != null)
              SlidableAction(
                onPressed: (_) {
                  HapticFeedback.lightImpact();
                  onDelete!();
                },
                backgroundColor: palette.brick,
                foregroundColor: palette.onAccent,
                icon: Icons.delete_rounded,
                label: l10n.delete,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(12),
                  bottomRight: Radius.circular(12),
                ),
              ),
          ],
        ),
        child: row,
      );
    }

    return row;
  }
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool isLoading;
  final IconData? icon;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: isLoading ? null : onPressed,
        child: isLoading
            ? SizedBox(
                height: 19,
                width: 19,
                child: CircularProgressIndicator(
                  color: palette.onAccent,
                  strokeWidth: 2,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18, color: palette.onAccent),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.onAccent,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.1,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class AppTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool obscureText;
  final TextInputType keyboardType;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final TextInputAction? textInputAction;
  final int maxLines;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final List<TextInputFormatter>? inputFormatters;

  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.prefixIcon,
    this.suffixIcon,
    this.validator,
    this.textInputAction,
    this.maxLines = 1,
    this.enabled = true,
    this.onChanged,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      textInputAction: textInputAction,
      maxLines: obscureText ? 1 : maxLines,
      enabled: enabled,
      onChanged: onChanged,
      inputFormatters: inputFormatters,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
        color: palette.ink,
        fontSize: 14,
      ),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: prefixIcon != null ? Icon(prefixIcon, size: 19) : null,
        suffixIcon: suffixIcon,
      ),
    );
  }
}
