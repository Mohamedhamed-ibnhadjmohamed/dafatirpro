import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../core/currency_provider.dart';
import '../../core/entry_categories.dart';
import '../../core/feedback_helper.dart';
import '../../core/formatters.dart';
import '../../core/ledger_helpers.dart';
import '../../core/session_provider.dart';
import '../../data/models/entry.dart';
import '../../data/repositories/entry_repository.dart';
import '../../data/repositories/ledger_repository.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/carnet_ui.dart';
import '../widgets/empty_state.dart';

/// Écran de statistiques : graphiques et répartition par cahier.
class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});
  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

/// État interne de l'écran d'analyses.
class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final _ledgerRepo = LedgerRepository();
  final _entryRepo = EntryRepository();
  double _totalIncome = 0;
  double _totalExpense = 0;
  List<_LedgerStat> _ledgerStats = [];
  Map<String, double> _categoryStats = {};
  List<_MonthFlow> _monthlyFlows = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  /// Calcule les statistiques globales, mensuelles et par cahier.
  Future<void> _load() async {
    final userId = context.read<SessionProvider>().currentUserId ?? 1;
    final l10n = AppLocalizations.of(context);
    setState(() => _loading = true);
    try {
      final ledgers = await _ledgerRepo.getLedgersByUser(userId);
      double totalInc = 0, totalExp = 0;
      final List<_LedgerStat> stats = [];

      final now = DateTime.now();
      final monthKeys = <String>[];
      final monthLabels = <String>[];
      for (var i = 4; i >= 0; i--) {
        final month = DateTime(now.year, now.month - i);
        monthKeys.add('${month.year}-${month.month}');
        monthLabels.add(l10n.shortMonthName(month.month));
      }
      final incByMonth = {for (final key in monthKeys) key: 0.0};
      final expByMonth = {for (final key in monthKeys) key: 0.0};

      for (final l in ledgers) {
        final inc = await _entryRepo.getIncomeByLedger(l.id!);
        final exp = await _entryRepo.getExpenseByLedger(l.id!);
        totalInc += inc;
        totalExp += exp;
        stats.add(
          _LedgerStat(
            name: l.name,
            color: parseLedgerColor(l.color),
            icon: ledgerIconMap[l.icon] ?? Icons.menu_book_outlined,
            income: inc,
            expense: exp,
            balance: inc - exp,
          ),
        );

        final entries = await _entryRepo.getEntriesByLedger(l.id!);
        for (final entry in entries) {
          final key = '${entry.date.year}-${entry.date.month}';
          if (!incByMonth.containsKey(key)) continue;
          if (entry.type == EntryType.income) {
            incByMonth[key] = incByMonth[key]! + entry.amount;
          } else {
            expByMonth[key] = expByMonth[key]! + entry.amount;
          }
        }
      }

      final catStats = await _entryRepo.getExpensesByCategory(userId);

      if (!mounted) return;
      setState(() {
        _totalIncome = totalInc;
        _totalExpense = totalExp;
        _ledgerStats = stats;
        _categoryStats = catStats;
        _monthlyFlows = List.generate(
          monthKeys.length,
          (i) => _MonthFlow(
            label: monthLabels[i],
            income: incByMonth[monthKeys[i]] ?? 0,
            expense: expByMonth[monthKeys[i]] ?? 0,
          ),
        );
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showError(context, l10n.genericError(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    final net = _totalIncome - _totalExpense;
    final currency = context.watch<CurrencyProvider>().symbol;
    final now = DateTime.now();

    return Scaffold(
      backgroundColor: palette.paper,
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _load,
                    color: palette.accent,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 28),
                      children: [
                        PageHeader(
                          eyebrow: l10n.yourActivity,
                          title: l10n.statistics,
                          actions: [
                            StatusPill(
                              label:
                                  '${l10n.monthName(now.month)} ${now.year}',
                              icon: Icons.calendar_today_outlined,
                              color: palette.ink3,
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: _SummaryCard(
                            net: net,
                            totalIncome: _totalIncome,
                            totalExpense: _totalExpense,
                            currency: currency,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                          child: _FlowCard(flows: _monthlyFlows),
                        ),
                        if (_categoryStats.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                            child: _CategoryBreakdown(
                              stats: _categoryStats,
                              currency: currency,
                            ),
                          ),
                        SectionHeading(
                          title: l10n.perLedger,
                          padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: _ledgerStats.isEmpty
                              ? EmptyState(
                                  icon: Icons.insights_outlined,
                                  iconSize: 48,
                                  message: l10n.noData,
                                  subtitle: l10n.noEntries,
                                  paddingTop: 18,
                                )
                              : Column(
                                  children: _ledgerStats
                                      .map(
                                        (s) => Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 9),
                                          child: _LedgerStatCard(
                                            stat: s,
                                            currency: currency,
                                          ),
                                        ),
                                      )
                                      .toList(),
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

/// Résumé du solde net et des deux flux.
class _SummaryCard extends StatelessWidget {
  final double net;
  final double totalIncome;
  final double totalExpense;
  final String currency;

  const _SummaryCard({
    required this.net,
    required this.totalIncome,
    required this.totalExpense,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final positive = net >= 0;

    return CarnetCard(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.netBalance.toUpperCase(),
                  style: text.labelMedium?.copyWith(
                    color: palette.ink3,
                    fontSize: 10,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              StatusPill(
                label: l10n.thisMonth,
                icon: positive
                    ? Icons.trending_up_rounded
                    : Icons.trending_down_rounded,
                color: positive ? palette.forest : palette.brick,
              ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '${positive ? '+' : ''}${formatMoney(net)}',
                  style: text.displaySmall?.copyWith(
                    color: positive ? palette.ink : palette.brick,
                    fontSize: 32,
                  ),
                ),
                const SizedBox(width: 7),
                Text(
                  currency,
                  style: text.labelLarge?.copyWith(
                    color: palette.ink3,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 13),
          Divider(color: palette.rule, height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _FlowMetric(
                  label: l10n.incomes,
                  amount: formatMoney(totalIncome),
                  currency: currency,
                  icon: Icons.arrow_downward_rounded,
                  color: palette.forest,
                ),
              ),
              Container(
                width: 1,
                height: 30,
                margin: const EdgeInsets.symmetric(horizontal: 12),
                color: palette.rule,
              ),
              Expanded(
                child: _FlowMetric(
                  label: l10n.expenses,
                  amount: formatMoney(totalExpense),
                  currency: currency,
                  icon: Icons.arrow_upward_rounded,
                  color: palette.brick,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FlowMetric extends StatelessWidget {
  final String label;
  final String amount;
  final String currency;
  final IconData icon;
  final Color color;

  const _FlowMetric({
    required this.label,
    required this.amount,
    required this.currency,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        Container(
          width: 27,
          height: 27,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 15, color: color),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.toUpperCase(),
                style: text.labelSmall?.copyWith(
                  color: palette.ink3,
                  fontSize: 10,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  '$amount $currency',
                  style: text.titleSmall?.copyWith(
                    color: color,
                    fontSize: 12,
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

/// Graphique en barres des flux des cinq derniers mois.
class _FlowCard extends StatelessWidget {
  final List<_MonthFlow> flows;

  const _FlowCard({required this.flows});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final maxValue = flows.fold<double>(
      0,
      (max, f) => [max, f.income, f.expense].reduce((a, b) => a > b ? a : b),
    );

    return CarnetCard(
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.lastFiveMonths,
                  style: text.titleSmall?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _LegendDot(color: palette.forest, label: l10n.incomes),
              const SizedBox(width: 10),
              _LegendDot(color: palette.brick, label: l10n.expenses),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 112,
            child: CustomPaint(
              painter: _RuleLinesPainter(color: palette.rule.withValues(alpha: 0.65)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: flows.map((flow) {
                  final incHeight =
                      maxValue > 0 ? (flow.income / maxValue) * 76 : 0.0;
                  final expHeight =
                      maxValue > 0 ? (flow.expense / maxValue) * 76 : 0.0;
                  return Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        SizedBox(
                          height: 78,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _Bar(
                                height: flow.income > 0 ? incHeight + 3 : 0,
                                color: palette.forest,
                              ),
                              const SizedBox(width: 3),
                              _Bar(
                                height: flow.expense > 0 ? expHeight + 3 : 0,
                                color: palette.brick.withValues(alpha: 0.85),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          flow.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.labelSmall?.copyWith(
                            color: palette.ink3,
                            fontSize: 10,
                            letterSpacing: 0,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  final double height;
  final Color color;

  const _Bar({required this.height, required this.color});

  @override
  Widget build(BuildContext context) {
    if (height <= 0) return const SizedBox(width: 8);
    return Container(
      width: 8,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(3),
          bottom: Radius.circular(1),
        ),
      ),
    );
  }
}

class _RuleLinesPainter extends CustomPainter {
  final Color color;
  const _RuleLinesPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (var i = 0; i < 5; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RuleLinesPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Donut et légende des dépenses par catégorie.
class _CategoryBreakdown extends StatelessWidget {
  final Map<String, double> stats;
  final String currency;

  const _CategoryBreakdown({
    required this.stats,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final sorted = stats.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = sorted.fold<double>(0, (sum, e) => sum + e.value);
    if (total == 0) return const SizedBox.shrink();

    return CarnetCard(
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.expensesByCategory,
            style: text.titleSmall?.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 104,
                height: 104,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 33,
                        startDegreeOffset: -90,
                        sections: sorted.map((entry) {
                          final cat = EntryCategory.fromKey(entry.key);
                          return PieChartSectionData(
                            value: entry.value,
                            color: cat?.color ?? palette.ink3,
                            showTitle: false,
                            radius: 18,
                          );
                        }).toList(),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          formatMoney(total).split(',').first,
                          style: text.titleSmall?.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          currency,
                          style: text.labelSmall?.copyWith(
                            color: palette.ink3,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  children: sorted.take(5).map((entry) {
                    final cat = EntryCategory.fromKey(entry.key);
                    final percent = entry.value / total * 100;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: cat?.color ?? palette.ink3,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              cat?.localizedName(lang) ?? entry.key,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.bodySmall?.copyWith(
                                color: palette.ink2,
                                fontSize: 10.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            formatMoney(entry.value),
                            style: text.labelSmall?.copyWith(
                              color: palette.ink,
                              fontSize: 10,
                              letterSpacing: 0,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 5),
                          SizedBox(
                            width: 30,
                            child: Text(
                              '${percent.toStringAsFixed(0)} %',
                              textAlign: TextAlign.right,
                              style: text.labelSmall?.copyWith(
                                color: palette.ink3,
                                fontSize: 10,
                                letterSpacing: 0,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Carte de statistiques détaillées d'un cahier avec barre de ratio.
class _LedgerStatCard extends StatelessWidget {
  final _LedgerStat stat;
  final String currency;

  const _LedgerStatCard({required this.stat, required this.currency});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final total = stat.income + stat.expense;
    final incRatio = total > 0 ? stat.income / total : 0.0;
    final positive = stat.balance >= 0;

    return CarnetCard(
      padding: EdgeInsets.zero,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 3.5, color: stat.color),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
                child: Row(
                  children: [
                    IconBadge(
                      icon: stat.icon,
                      color: stat.color,
                      size: 38,
                      iconSize: 18,
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            stat.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.titleSmall?.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: SizedBox(
                              height: 4,
                              child: Row(
                                children: [
                                  Flexible(
                                    flex: (incRatio * 100).round().clamp(1, 99),
                                    child: Container(color: palette.forest),
                                  ),
                                  Flexible(
                                    flex: ((1 - incRatio) * 100)
                                        .round()
                                        .clamp(1, 99),
                                    child: Container(color: palette.brick),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '${l10n.incomes} ${formatMoney(stat.income)} · '
                            '${l10n.expenses} ${formatMoney(stat.expense)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.labelSmall?.copyWith(
                              color: palette.ink3,
                              fontSize: 10,
                              letterSpacing: 0,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${positive ? '+' : ''}${formatMoney(stat.balance)}',
                            style: text.titleSmall?.copyWith(
                              color: positive ? palette.forest : palette.brick,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          l10n.balance,
                          style: text.labelSmall?.copyWith(
                            color: palette.ink3,
                            fontSize: 10,
                            letterSpacing: 0,
                          ),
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
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: context.palette.ink3,
                fontSize: 10,
                letterSpacing: 0,
              ),
        ),
      ],
    );
  }
}

/// Données statistiques d'un cahier.
class _LedgerStat {
  final String name;
  final Color color;
  final IconData icon;
  final double income;
  final double expense;
  final double balance;

  const _LedgerStat({
    required this.name,
    required this.color,
    required this.icon,
    required this.income,
    required this.expense,
    required this.balance,
  });
}

class _MonthFlow {
  final String label;
  final double income;
  final double expense;

  const _MonthFlow({
    required this.label,
    required this.income,
    required this.expense,
  });
}
