import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/feedback_helper.dart';
import '../../core/ledger_helpers.dart';
import '../../core/responsive.dart';
import '../../core/staggered_animation.dart';
import '../../core/session_provider.dart';
import '../../core/currency_provider.dart';
import '../../data/models/ledger.dart';
import '../../data/repositories/entry_repository.dart';
import '../../data/repositories/ledger_repository.dart';
import '../widgets/dashboard_widgets.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/empty_state.dart';
import '../widgets/shimmer_fab.dart';

/// Écran listant tous les cahiers de l'utilisateur.
class LedgersScreen extends StatefulWidget {
  const LedgersScreen({super.key});
  @override
  State<LedgersScreen> createState() => _LedgersScreenState();
}

/// État interne de l'écran des cahiers.
class _LedgersScreenState extends State<LedgersScreen> {
  final _ledgerRepo = LedgerRepository();
  final _entryRepo = EntryRepository();
  List<Ledger> _ledgers = [];
  Map<int, double> _balances = {};
  Map<int, double> _expenses = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Charge la liste des cahiers et leurs soldes depuis la base.
  Future<void> _load() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _loading = true);
    try {
      final userId = context.read<SessionProvider>().currentUserId ?? 1;
      final ledgers = await _ledgerRepo.getLedgersByUser(userId);
      final Map<int, double> balances = {};
      final Map<int, double> expenses = {};
      for (final l in ledgers) {
        balances[l.id!] = await _entryRepo.getBalanceByLedger(l.id!);
        expenses[l.id!] = await _entryRepo.getExpenseByLedger(l.id!);
      }
      if (!mounted) return;
      setState(() { _ledgers = ledgers; _balances = balances; _expenses = expenses; _loading = false; });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showError(context, l10n.genericError(e));
    }
  }




  @override
  Widget build(BuildContext context) {
    final padding = responsivePadding(context);
    final l10n = AppLocalizations.of(context);
    final currency = context.watch<CurrencyProvider>().symbol;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(l10n.myLedgers),
        actions: [
          if (_ledgers.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Chip(
                label: Text('${_ledgers.length}'),
                backgroundColor: Theme.of(context).colorScheme.surface,
              ),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: EdgeInsets.only(left: padding.left, right: padding.right, top: padding.top, bottom: 80),
          children: [
            if (_loading)
              const Center(child: Padding(padding: EdgeInsets.all(60), child: CircularProgressIndicator()))
            else if (_ledgers.isEmpty)
              EmptyState(icon: Icons.book_outlined, iconSize: 70, message: l10n.noLedgers, subtitle: l10n.goToLedgersTab, paddingTop: 60)
            else
              // Liste des cahiers avec animation staggered et Hero
              ...(_ledgers.toList().asMap().entries.map((e) {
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
                          final l10n = AppLocalizations.of(context);
                          final result = await context.push('/ledger-detail', extra: l);
                          if (result == true) {
                            _load();
                            if (context.mounted) {
                              showSuccess(context, l10n.ledgerDeleted);
                            }
                          }
                        },
                      ),
                    ),
                  ),
                );
              })),
          ],
        ),
      ),
      floatingActionButton: ShimmerFab(
        child: FloatingActionButton.extended(
          onPressed: () async {
            HapticFeedback.lightImpact();
            final result = await context.push('/add-ledger', extra: {'ledger': null});
            if (result == true) _load();
          },
          icon: const Icon(Icons.add),
          label: Text(l10n.newLedger),
        ),
      ),
    );
  }


}
