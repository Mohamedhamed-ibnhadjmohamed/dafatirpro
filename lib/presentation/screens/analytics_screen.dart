import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/app_theme.dart';
import '../../core/entry_categories.dart';
import '../../core/feedback_helper.dart';
import '../../core/ledger_helpers.dart';
import '../../core/responsive.dart';
import '../../core/session_provider.dart';
import '../../data/repositories/entry_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../data/repositories/ledger_repository.dart';
import '../../core/currency_provider.dart';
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
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Calcule les statistiques globales et par cahier.
  Future<void> _load() async {
    final userId = context.read<SessionProvider>().currentUserId ?? 1;
    final l10n = AppLocalizations.of(context);
    setState(() => _loading = true);
    try {
      final ledgers = await _ledgerRepo.getLedgersByUser(userId);
      double totalInc = 0, totalExp = 0;
      final List<_LedgerStat> stats = [];

      for (final l in ledgers) {
        final inc = await _entryRepo.getIncomeByLedger(l.id!);
        final exp = await _entryRepo.getExpenseByLedger(l.id!);
        totalInc += inc;
        totalExp += exp;
        stats.add(_LedgerStat(
          name: l.name,
          color: parseLedgerColor(l.color),
          income: inc,
          expense: exp,
          balance: inc - exp,
        ));
      }

      final catStats = await _entryRepo.getExpensesByCategory(userId);

      if (!mounted) return;
      setState(() {
        _totalIncome = totalInc;
        _totalExpense = totalExp;
        _ledgerStats = stats;
        _categoryStats = catStats;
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
    final cs = Theme.of(context).colorScheme;
    final padding = responsivePadding(context);
    final l10n = AppLocalizations.of(context);
    final net = _totalIncome - _totalExpense;
    final currency = context.watch<CurrencyProvider>().symbol;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(title: Text(l10n.statistics)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: EdgeInsets.only(left: padding.left, right: padding.right, top: padding.top, bottom: 80),
                children: [
                  RepaintBoundary(child: _SummaryCard(net: net, totalIncome: _totalIncome, totalExpense: _totalExpense, cs: cs, currency: currency)),
                  const SizedBox(height: 24),
                  RepaintBoundary(child: _ProgressBar(totalIncome: _totalIncome, totalExpense: _totalExpense, cs: cs, currency: currency)),
                  const SizedBox(height: 28),
                  RepaintBoundary(child: _PieChartSection(totalIncome: _totalIncome, totalExpense: _totalExpense, cs: cs)),
                  const SizedBox(height: 28),
                  // Diagramme en barres comparatif (nécessite au moins 2 cahiers)
                  if (_ledgerStats.length > 1)
                    RepaintBoundary(child: _BarChartSection(stats: _ledgerStats, cs: cs)),
                  const SizedBox(height: 28),
                  if (_categoryStats.isNotEmpty)
                    RepaintBoundary(child: _CategoryPieChart(stats: _categoryStats, cs: cs, currency: currency)),
                  const SizedBox(height: 28),
                  Text(l10n.perLedger,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: cs.onSurface)),
                  const SizedBox(height: 12),
                  if (_ledgerStats.isEmpty)
                    EmptyState(icon: Icons.bar_chart_outlined, iconSize: 50, message: l10n.noData, paddingTop: 30)
                  else
                    // Fiches statistiques par cahier
                    ...(_ledgerStats.map((s) => RepaintBoundary(
                      key: ValueKey('stat-${s.name}'),
                      child: _LedgerStatCard(stat: s, cs: cs, currency: currency),
                    ))),
                ],
              ),
            ),
    );
  }
}

/// Section du diagramme circulaire (camembert) revenus / dépenses.
class _PieChartSection extends StatelessWidget {
  final double totalIncome;
  final double totalExpense;
  final ColorScheme cs;
  const _PieChartSection({required this.totalIncome, required this.totalExpense, required this.cs});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final total = totalIncome + totalExpense;
    if (total == 0) return const SizedBox.shrink(); // Pas de données
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.chartBreakdown, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: cs.onSurface)),
        const SizedBox(height: 16),
        SizedBox(
          height: 200,
          child: Row(
            children: [
              Expanded(
                child: PieChart(
                  PieChartData(
                    sections: [
                      // Section des revenus
                      PieChartSectionData(
                        value: totalIncome,
                        color: AppColors.success,
                        title: '${(totalIncome / total * 100).toStringAsFixed(0)}%',
                        titleStyle: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                        radius: 50,
                      ),
                      // Section des dépenses
                      PieChartSectionData(
                        value: totalExpense,
                        color: AppColors.danger,
                        title: '${(totalExpense / total * 100).toStringAsFixed(0)}%',
                        titleStyle: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                        radius: 50,
                      ),
                    ],
                    sectionsSpace: 2,
                    centerSpaceRadius: 30, // Taille du trou central
                  ),
                ),
              ),
              // Légende
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _LegendDot(color: AppColors.success, label: l10n.incomes, cs: cs),
                  const SizedBox(height: 10),
                  _LegendDot(color: AppColors.danger, label: l10n.expenses, cs: cs),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Section du diagramme en barres comparant les revenus/dépenses par cahier.
class _BarChartSection extends StatelessWidget {
  final List<_LedgerStat> stats;
  final ColorScheme cs;
  const _BarChartSection({required this.stats, required this.cs});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Montant maximum pour l'échelle
    final maxAmount = stats.fold<double>(0, (m, s) => s.income > m ? s.income : (s.expense > m ? s.expense : m));
    if (maxAmount == 0) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.ledgerComparison, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: cs.onSurface)),
        const SizedBox(height: 16),
        SizedBox(
          height: 200,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: maxAmount * 1.2, // 20% de marge au-dessus
              barTouchData: BarTouchData(enabled: false),
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, _) {
                    final i = value.toInt();
                    if (i < 0 || i >= stats.length) return const SizedBox();
                    return Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(stats[i].name.length > 6 ? '${stats[i].name.substring(0, 6)}...' : stats[i].name,
                          style: TextStyle(color: cs.onSurface.withValues(alpha: 0.6), fontSize: 10)),
                    );
                  },
                  reservedSize: 28,
                )),
                leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40,
                    getTitlesWidget: (value, _) => Text('${value.toInt()}', style: TextStyle(color: cs.onSurface.withValues(alpha: 0.5), fontSize: 10)))),
                topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              gridData: FlGridData(show: true, drawVerticalLine: false,
                  horizontalInterval: maxAmount * 0.3,
                  getDrawingHorizontalLine: (value) => FlLine(color: cs.onSurface.withValues(alpha: 0.08), strokeWidth: 1)),
              borderData: FlBorderData(show: false),
              // Barres positives (revenus) et négatives (dépenses)
              barGroups: stats.asMap().entries.map((e) {
                return BarChartGroupData(x: e.key, barRods: [
                  BarChartRodData(toY: e.value.income, color: AppColors.success, width: 10, borderRadius: const BorderRadius.vertical(top: Radius.circular(4))),
                  BarChartRodData(toY: -e.value.expense, color: AppColors.danger, width: 10, borderRadius: const BorderRadius.vertical(top: Radius.circular(4))),
                ]);
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _LegendDot(color: AppColors.success, label: l10n.incomes, cs: cs),
            const SizedBox(width: 20),
            _LegendDot(color: AppColors.danger, label: l10n.expenses, cs: cs),
          ],
        ),
      ],
    );
  }
}

/// Point de légende coloré avec son libellé.
class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  final ColorScheme cs;
  const _LegendDot({required this.color, required this.label, required this.cs});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(color: cs.onSurface.withValues(alpha: 0.7), fontSize: 12)),
      ],
    );
  }
}

/// Carte de résumé : solde net avec dégradé et mini-badges.
class _SummaryCard extends StatelessWidget {
  final double net;
  final double totalIncome;
  final double totalExpense;
  final ColorScheme cs;
  final String currency;
  const _SummaryCard({required this.net, required this.totalIncome, required this.totalExpense, required this.cs, required this.currency});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [AppColors.primary, AppColors.secondary], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text(l10n.netBalance, style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13)),
          const SizedBox(height: 6),
          // Solde net formaté
          FittedBox(
            child: Text('${net >= 0 ? '+' : ''}${net.toStringAsFixed(2)} $currency',
                style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _SummaryBadge(label: l10n.incomes, amount: totalIncome, color: AppColors.success, currency: currency),
              _SummaryBadge(label: l10n.expenses, amount: totalExpense, color: AppColors.danger, currency: currency),
            ],
          ),
        ],
      ),
    );
  }
}

/// Barre de progression proportionnelle revenus / dépenses.
class _ProgressBar extends StatelessWidget {
  final double totalIncome;
  final double totalExpense;
  final ColorScheme cs;
  final String currency;
  const _ProgressBar({required this.totalIncome, required this.totalExpense, required this.cs, required this.currency});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final total = totalIncome + totalExpense;
    if (total == 0) return const SizedBox.shrink();
    final ratio = totalIncome / total; // Ratio des revenus
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.breakdown, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: cs.onSurface)),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            height: 24,
            child: Row(
              children: [
                // Part des revenus
                Flexible(
                  flex: (ratio * 100).round().clamp(1, 99),
                  child: Container(color: AppColors.success, alignment: Alignment.center,
                      child: Text('${(ratio * 100).toStringAsFixed(0)}%', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold))),
                ),
                // Part des dépenses
                Flexible(
                  flex: ((1 - ratio) * 100).round().clamp(1, 99),
                  child: Container(color: AppColors.danger, alignment: Alignment.center,
                      child: Text('${((1 - ratio) * 100).toStringAsFixed(0)}%', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold))),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${l10n.incomes} ${totalIncome.toStringAsFixed(0)} $currency',
                style: TextStyle(color: AppColors.success, fontSize: 12, fontWeight: FontWeight.w600)),
            Text('${l10n.expenses} ${totalExpense.toStringAsFixed(0)} $currency',
                style: TextStyle(color: AppColors.danger, fontSize: 12, fontWeight: FontWeight.w600)),
          ],
        ),
      ],
    );
  }
}

/// Petit badge de résumé pour un montant (utilisé dans _SummaryCard).
class _SummaryBadge extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;
  final String currency;
  const _SummaryBadge({required this.label, required this.amount, required this.color, required this.currency});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(height: 8, width: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
            Text('${amount.toStringAsFixed(2)} $currency',
                style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }
}

/// Données statistiques d'un cahier (nom, couleur, revenus, dépenses, solde).
class _LedgerStat {
  final String name;
  final Color color;
  final double income;
  final double expense;
  final double balance;
  const _LedgerStat({required this.name, required this.color, required this.income, required this.expense, required this.balance});
}

/// Diagramme circulaire montrant la répartition des dépenses par catégorie.
class _CategoryPieChart extends StatelessWidget {
  final Map<String, double> stats;
  final ColorScheme cs;
  final String currency;
  const _CategoryPieChart({required this.stats, required this.cs, required this.currency});

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final total = stats.values.fold<double>(0, (a, b) => a + b);
    if (total == 0) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Dépenses par catégorie', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: cs.onSurface)),
        const SizedBox(height: 16),
        SizedBox(
          height: 200,
          child: Row(
            children: [
              Expanded(
                child: PieChart(
                  PieChartData(
                    sections: stats.entries.map((e) {
                      final cat = EntryCategory.fromKey(e.key);
                      return PieChartSectionData(
                        value: e.value,
                        color: cat?.color ?? Colors.grey,
                        title: '${(e.value / total * 100).toStringAsFixed(0)}%',
                        titleStyle: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                        radius: 45,
                      );
                    }).toList(),
                    sectionsSpace: 2,
                    centerSpaceRadius: 28,
                  ),
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: stats.entries.map((e) {
                  final cat = EntryCategory.fromKey(e.key);
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(width: 10, height: 10, decoration: BoxDecoration(color: cat?.color ?? Colors.grey, shape: BoxShape.circle)),
                        const SizedBox(width: 6),
                        Text('${cat?.localizedName(lang) ?? e.key} ${e.value.toStringAsFixed(0)} $currency',
                            style: TextStyle(color: cs.onSurface.withValues(alpha: 0.7), fontSize: 11)),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Carte de statistiques détaillées d'un cahier avec barre de ratio.
class _LedgerStatCard extends StatelessWidget {
  final _LedgerStat stat;
  final ColorScheme cs;
  final String currency;
  const _LedgerStatCard({required this.stat, required this.cs, required this.currency});

  @override
  Widget build(BuildContext context) {
    final total = stat.income + stat.expense;
    final incRatio = total > 0 ? stat.income / total : 0.5; // Ratio des revenus
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête : nom et solde
          Row(
            children: [
              Container(height: 10, width: 10, decoration: BoxDecoration(color: stat.color, shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Text(stat.name, style: TextStyle(color: cs.onSurface, fontWeight: FontWeight.w600, fontSize: 14)),
              const Spacer(),
              Text('${stat.balance >= 0 ? '+' : ''}${stat.balance.toStringAsFixed(2)} $currency',
                  style: TextStyle(color: stat.balance >= 0 ? AppColors.success : AppColors.danger, fontWeight: FontWeight.bold, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 8),
          // Barre de ratio revenus/dépenses
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 8,
              child: Row(
                children: [
                  Flexible(flex: (incRatio * 100).round().clamp(1, 99),
                      child: Container(color: AppColors.success)),
                  Flexible(flex: ((1 - incRatio) * 100).round().clamp(1, 99),
                      child: Container(color: AppColors.danger)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          // Montants
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${AppLocalizations.of(context).incomes}: ${stat.income.toStringAsFixed(0)}', style: TextStyle(color: AppColors.success, fontSize: 11)),
              Text('${AppLocalizations.of(context).expenses}: ${stat.expense.toStringAsFixed(0)}', style: TextStyle(color: AppColors.danger, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}
