import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

import '../../core/app_theme.dart';
import '../../core/entry_categories.dart';
import '../../core/responsive.dart';
import '../../data/models/entry.dart';
import '../../l10n/app_localizations.dart';
import 'metric_display.dart';

class BalanceCard extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final isTabletOrWider = isTablet(context) || isDesktop(context);
    final l10n = AppLocalizations.of(context);
    final trendUp = totalIncome >= totalExpense;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isTabletOrWider ? 28 : 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [const Color(0xFF4F46E5), const Color(0xFF7C3AED), const Color(0xFFA855F7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7C3AED).withValues(alpha: 0.4),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.totalBalance,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: responsiveFontSize(context, mobile: 14, tablet: 15),
                ),
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${totalBalance.toStringAsFixed(2)} $currency',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isTabletOrWider ? 36 : 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      trendUp ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                      color: Colors.white.withValues(alpha: 0.7),
                      size: 28,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  MetricDisplay(
                    label: l10n.incomes,
                    value: totalIncome,
                    icon: Icons.arrow_upward_rounded,
                    color: AppColors.success,
                    currency: currency,
                    showIconContainer: true,
                  ),
                  MetricDisplay(
                    label: l10n.expenses,
                    value: totalExpense,
                    icon: Icons.arrow_downward_rounded,
                    color: AppColors.danger,
                    currency: currency,
                    showIconContainer: true,
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            top: -20,
            right: -20,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
          Positioned(
            top: -40,
            right: 20,
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.04),
              ),
            ),
          ),
        ],
      ),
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
    final isPositive = balance >= 0;
    final cs = Theme.of(context).colorScheme;
    final budgetRatio = budget != null && budget! > 0 ? (expense / budget!).clamp(0.0, 1.0) : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: cs.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            onTap();
          },
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: color.withValues(alpha: 0.25)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  Container(
                    width: 5,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(AppRadius.md),
                        bottomLeft: Radius.circular(AppRadius.md),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [color.withValues(alpha: 0.3), color.withValues(alpha: 0.08)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(icon, color: color, size: 24),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 15),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (description != null && description!.isNotEmpty)
                                  Text(
                                    description!,
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: cs.onSurface.withValues(alpha: 0.55),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '$balance $currency',
                                style: TextStyle(
                                  color: isPositive ? AppColors.success : AppColors.danger,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (budgetRatio != null) ...[
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '${(budgetRatio * 100).toStringAsFixed(0)}%',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: expense > budget! ? AppColors.danger : AppColors.success,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    SizedBox(
                                      width: 60,
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(4),
                                        child: LinearProgressIndicator(
                                          value: budgetRatio,
                                          minHeight: 4,
                                          backgroundColor: cs.onSurface.withValues(alpha: 0.1),
                                          valueColor: AlwaysStoppedAnimation(
                                            expense > budget! ? AppColors.danger : AppColors.success,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                              const SizedBox(height: 4),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (onEdit != null)
                                    GestureDetector(
                                      onTap: () {
                                        HapticFeedback.lightImpact();
                                        onEdit!();
                                      },
                                      child: Icon(Icons.edit_outlined, color: cs.onSurface.withValues(alpha: 0.38), size: 16),
                                    ),
                                  if (onEdit != null && onDelete != null)
                                    const SizedBox(width: 10),
                                  if (onDelete != null)
                                    GestureDetector(
                                      onTap: () {
                                        HapticFeedback.lightImpact();
                                        onDelete!();
                                      },
                                      child: Icon(Icons.delete_outline, color: cs.onSurface.withValues(alpha: 0.38), size: 18),
                                    ),
                                ],
                              ),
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
        ),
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

  String _relativeDate(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    if (diff < 7) return '$diff days ago';
    if (diff < 30) return '${diff ~/ 7} weeks ago';
    if (diff < 365) return '${diff ~/ 30} months ago';
    return '${diff ~/ 365} years ago';
  }

  @override
  Widget build(BuildContext context) {
    final isIncome = type == EntryType.income;
    final color = isIncome ? AppColors.success : AppColors.danger;
    final catDef = EntryCategory.fromKey(category);
    final icon = catDef?.icon ?? (isIncome ? Icons.add_circle_outline : Icons.remove_circle_outline);
    final iconColor = catDef?.color ?? color;
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final label = catDef?.localizedName(lang) ?? (isIncome ? l10n.income : l10n.expense);
    final cs = Theme.of(context).colorScheme;
    final relativeDate = _relativeDate(date);

    final card = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: color.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 48,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              onEdit?.call();
            },
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                onEdit?.call();
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          description ?? label,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                      if (isRecurring) ...[
                        const SizedBox(width: 6),
                        Icon(Icons.repeat, size: 14, color: cs.primary),
                      ],
                    ],
                  ),
                  Text(
                    relativeDate,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: cs.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              onEdit?.call();
            },
            child: Text(
              '$amount $currency',
              style: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (onEdit != null || onDelete != null) {
      return Slidable(
        endActionPane: ActionPane(
          motion: const BehindMotion(),
          children: [
            if (onEdit != null)
              SlidableAction(
                onPressed: (_) {
                  HapticFeedback.lightImpact();
                  onEdit!();
                },
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                icon: Icons.edit_rounded,
                label: 'Edit',
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(AppRadius.md),
                  bottomLeft: Radius.circular(AppRadius.md),
                ),
              ),
            if (onDelete != null)
              SlidableAction(
                onPressed: (_) {
                  HapticFeedback.lightImpact();
                  onDelete!();
                },
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                icon: Icons.delete_rounded,
                label: 'Delete',
              ),
          ],
        ),
        child: card,
      );
    }

    return card;
  }
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool isLoading;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.secondary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
          elevation: 2,
          shadowColor: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.4),
        ),
        onPressed: isLoading ? null : onPressed,
        child: isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              )
            : Text(
                label,
                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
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
  final String? Function(String?)? validator;

  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.prefixIcon,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      style: TextStyle(color: cs.onSurface),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: cs.onSurface.withValues(alpha: 0.6)),
        prefixIcon: prefixIcon != null ? Icon(prefixIcon, color: cs.onSurface.withValues(alpha: 0.54)) : null,
        filled: true,
        fillColor: cs.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: cs.secondary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.danger),
        ),
      ),
    );
  }
}
