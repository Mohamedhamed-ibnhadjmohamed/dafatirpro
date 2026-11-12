import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../core/feedback_helper.dart';
import '../../core/ledger_helpers.dart';
import '../../core/session_manager.dart';
import '../../core/session_provider.dart';
import '../../core/staggered_animation.dart';
import '../../core/currency_provider.dart';
import '../../data/models/ledger.dart';
import '../../data/models/entry.dart';
import '../../data/repositories/entry_repository.dart';
import '../../data/repositories/ledger_repository.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/carnet_ui.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/dashboard_widgets.dart';
import '../widgets/empty_state.dart';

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
  double _totalBalance = 0;
  double _totalIncome = 0;
  double _totalExpense = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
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

  String _greeting(AppLocalizations l10n) {
    final hour = DateTime.now().hour;
    if (hour < 12) return l10n.goodMorning;
    if (hour < 18) return l10n.goodAfternoon;
    return l10n.goodEvening;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    final currency = context.watch<CurrencyProvider>().symbol;
    final user = SessionManager.instance.user;
    final fullName = user?.name.trim() ?? '';
    final firstName = fullName.isEmpty ? '' : fullName.split(RegExp(r'\s+')).first;
    final now = DateTime.now();
    final dateLabel =
        '${l10n.weekdayName(now.weekday)} ${now.day} ${l10n.monthName(now.month)}';

    return Scaffold(
      backgroundColor: palette.paper,
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: RefreshIndicator(
              onRefresh: _load,
              color: palette.accent,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                children: [
                  PageHeader(
                    eyebrow: dateLabel,
                    title: firstName.isEmpty
                        ? l10n.yourNotebook
                        : '${_greeting(l10n)}, $firstName',
                    actions: [
                      HeaderIconButton(
                        icon: Icons.notifications_none_rounded,
                        tooltip: l10n.recurringEntries,
                        onTap: () => context.push('/recurring-entries'),
                      ),
                      GestureDetector(
                        onTap: () => context.go('/profile'),
                        child: InitialsAvatar(name: fullName, size: 44),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: BalanceCard(
                      totalBalance: _totalBalance,
                      totalIncome: _totalIncome,
                      totalExpense: _totalExpense,
                      currency: currency,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const _QuickActions(),
                  SectionHeading(
                    title: l10n.ledgers,
                    trailing: _ledgers.isEmpty
                        ? null
                        : Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: StatusPill(
                              label: '${_ledgers.length}',
                              color: palette.ink3,
                            ),
                          ),
                    actionLabel: _ledgers.isEmpty ? null : l10n.seeAll,
                    onAction: _ledgers.isEmpty
                        ? null
                        : () => context.go('/ledgers'),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _buildLedgers(l10n, currency),
                  ),
                  if (_recentEntries.isNotEmpty) ...[
                    SectionHeading(title: l10n.recentEntries),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: CarnetGroup(
                        children: _recentEntries
                            .map(
                              (entry) => RepaintBoundary(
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
                                  onDelete: entry.id != null
                                      ? () => _deleteEntry(entry.id!)
                                      : null,
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLedgers(AppLocalizations l10n, String currency) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 36),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_ledgers.isEmpty) {
      return EmptyState(
        icon: Icons.menu_book_outlined,
        iconSize: 52,
        message: l10n.noLedgers,
        subtitle: l10n.goToLedgersTab,
        paddingTop: 18,
        actionLabel: l10n.newLedger,
        actionIcon: Icons.add_rounded,
        onAction: () async {
          final result = await context.push('/add-ledger');
          if (result == true && mounted) _load();
        },
      );
    }

    return Column(
      children: _ledgers.take(3).toList().asMap().entries.map((e) {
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
                icon: ledgerIconMap[l.icon] ?? Icons.menu_book_outlined,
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
      }).toList(),
    );
  }

  Future<void> _editEntry(Entry entry) async {
    final lid = entry.ledgerId;
    final result = await context.push(
      '/add-entry',
      extra: {'ledgerId': lid, 'entry': entry},
    );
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

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: QuickActionTile(
                icon: Icons.add_rounded,
                label: l10n.newEntry,
                primary: true,
                onTap: () => _startEntry(context),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: QuickActionTile(
                icon: Icons.note_add_outlined,
                label: l10n.newLedger,
                onTap: () => context.push('/add-ledger'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: QuickActionTile(
                icon: Icons.insights_rounded,
                label: l10n.statistics,
                onTap: () => context.go('/statistics'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _startEntry(BuildContext context) async {
    final state = context.findAncestorStateOfType<_DashboardScreenState>();
    if (state == null) return;
    if (state._ledgers.isEmpty) {
      final result = await context.push('/add-ledger');
      if (result == true && state.mounted) state._load();
      return;
    }

    final l10n = AppLocalizations.of(context);
    final ledger = await showCarnetSheet<Ledger>(
      context,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.newEntry,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                l10n.ledgers,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 420),
                child: SingleChildScrollView(
                  child: Column(
                    children: state._ledgers
                        .map(
                          (ledger) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: CarnetCard(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              onTap: () => popCarnetSheet(context, ledger),
                              child: Row(
                                children: [
                                  IconBadge(
                                    icon: ledgerIconMap[ledger.icon] ??
                                        Icons.menu_book_outlined,
                                    color: parseLedgerColor(ledger.color),
                                    size: 36,
                                    iconSize: 17,
                                  ),
                                  const SizedBox(width: 11),
                                  Expanded(
                                    child: Text(
                                      ledger.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.chevron_right_rounded,
                                    size: 18,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (ledger == null || !context.mounted) return;
    final result = await context.push(
      '/add-entry',
      extra: {'ledgerId': ledger.id},
    );
    if (result == true && state.mounted) state._load();
  }
}
