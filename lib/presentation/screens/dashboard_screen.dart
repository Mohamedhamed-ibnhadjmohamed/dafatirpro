import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/feedback_helper.dart';
import '../../core/ledger_helpers.dart';
import '../../core/responsive.dart';
import '../../core/staggered_animation.dart';
import '../../core/session_provider.dart';
import '../../core/currency_provider.dart';
import '../../data/models/ledger.dart';
import '../../data/models/entry.dart';
import '../../data/repositories/entry_repository.dart';
import '../../data/repositories/ledger_repository.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/dashboard_widgets.dart';
import '../widgets/empty_state.dart';
import '../widgets/confirm_dialog.dart';

/// Écran d'accueil du tableau de bord affichant le solde global et les cahiers.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

/// État interne du tableau de bord.
class _DashboardScreenState extends State<DashboardScreen> {
  final _ledgerRepo = LedgerRepository();
  final _entryRepo = EntryRepository();
  List<Ledger> _ledgers = [];
  List<Entry> _recentEntries = [];
  Map<int, double> _balances = {};
  Map<int, double> _expenses = {};
  // ignore: prefer_final_fields
  double _totalBalance = 0;
  double _totalIncome = 0;
  double _totalExpense = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Charge les cahiers et calibre les soldes depuis la base de données.
  Future<void> _load() async {
    final userId = context.read<SessionProvider>().currentUserId ?? 1;
    final l10n = AppLocalizations.of(context);
    setState(() => _loading = true);
    try {
      final ledgers = await _ledgerRepo.getLedgersByUser(userId);
      final Map<int, double> balances = {};
      double totalInc = 0, totalExp = 0;

      final Map<int, double> expenses = {};
      for (final l in ledgers) {
        final inc = await _entryRepo.getIncomeByLedger(l.id!);
        final exp = await _entryRepo.getExpenseByLedger(l.id!);
        balances[l.id!] = inc - exp;
        expenses[l.id!] = exp;
        totalInc += inc;
        totalExp += exp;
      }

      final recent = await _entryRepo.getRecentEntriesByUser(userId, limit: 5);

      if (!mounted) return;
      setState(() {
        _ledgers = ledgers;
        _recentEntries = recent;
        _balances = balances;
        _expenses = expenses;
        _totalBalance = totalInc - totalExp;
        _totalIncome = totalInc;
        _totalExpense = totalExp;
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
    final currency = context.watch<CurrencyProvider>().symbol;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(l10n.appTitle),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: EdgeInsets.only(left: padding.left, right: padding.right, top: padding.top, bottom: 80),
          children: [
            // Carte de solde global
            BalanceCard(
              totalBalance: _totalBalance,
              totalIncome: _totalIncome,
              totalExpense: _totalExpense,
              currency: currency,
            ),
            const SizedBox(height: 24),
            // En-tête de la section d'aperçu rapide
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.quickOverview,
                  style: TextStyle(
                    fontSize: responsiveFontSize(context, mobile: 18, tablet: 20),
                    fontWeight: FontWeight.bold,
                    color: cs.onSurface,
                  ),
                ),
                if (_ledgers.length > 3)
                  GestureDetector(
                    onTap: () => context.go('/ledgers'),
                    child: Text(
                      l10n.seeAll,
                      style: TextStyle(color: cs.primary, fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  )
                else
                  Text(
                    l10n.ledgersCount(_ledgers.length),
                    style: TextStyle(color: cs.onSurface.withValues(alpha: 0.54), fontSize: 13),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (_loading) const Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator())
            else if (_ledgers.isEmpty)
              EmptyState(icon: Icons.book_outlined, iconSize: 60, message: l10n.noLedgers, subtitle: l10n.goToLedgersTab, paddingTop: 40)
            else
              // Affiche les 3 premiers cahiers avec animation staggered
              ...(_ledgers.take(3).toList().asMap().entries.map((e) {
                final l = e.value;
                final i = e.key;
                return RepaintBoundary(
                  key: ValueKey('ledger-card-${l.id}'),
                  child: StaggeredFadeIn(
                    index: i,
                    child: Hero(
                      tag: 'ledger-${l.id}',
                      child: LedgerCard(
                        title: l.name,
                        description: l.description,
                        balance: _balances[l.id!] ?? 0,
                        expense: _expenses[l.id!] ?? 0,
                        color: parseLedgerColor(l.color),
                        icon: ledgerIconMap[l.icon] ?? Icons.book,
                        budget: l.budget,
                        currency: currency,
                        onTap: () async {
                          final result = await context.push('/ledger-detail', extra: l);
                          if (result == true && mounted) _load();
                        },
                      ),
                    ),
                  ),
                );
              })),
            if (_recentEntries.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text(
                l10n.recentEntries,
                style: TextStyle(
                  fontSize: responsiveFontSize(context, mobile: 18, tablet: 20),
                  fontWeight: FontWeight.bold,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              ..._recentEntries.map((entry) => RepaintBoundary(
                key: ValueKey('recent-entry-${entry.id}'),
                child: EntryCard(
                  type: entry.type,
                  amount: entry.amount,
                  description: entry.description,
                  category: entry.category,
                  date: entry.date,
                  isRecurring: entry.isRecurring,
                  currency: currency,
                  onEdit: () => _editEntry(entry),
                  onDelete: entry.id != null ? () => _deleteEntry(entry.id!) : null,
                ),
              )),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _editEntry(Entry entry) async {
    final lid = entry.ledgerId;
    final result = await context.push('/add-entry', extra: {'ledgerId': lid, 'entry': entry});
    if (result == true && mounted) _load();
  }

  Future<void> _deleteEntry(int id) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.deleteTitle,
      message: l10n.confirmDeleteEntry,
      confirmLabel: l10n.delete,
      cancelLabel: l10n.cancel,
    );
    if (confirmed != true) return;
    try {
      await _entryRepo.deleteEntry(id);
      if (!mounted) return;
      showSuccess(context, l10n.entryDeleted);
      _load();
    } catch (e) {
      if (!mounted) return;
      showError(context, l10n.genericError(e));
    }
  }
}


