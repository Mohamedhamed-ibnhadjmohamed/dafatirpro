import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../core/currency_provider.dart';
import '../../core/feedback_helper.dart';
import '../../core/ledger_helpers.dart';
import '../../core/session_provider.dart';
import '../../core/staggered_animation.dart';
import '../../data/models/ledger.dart';
import '../../data/repositories/entry_repository.dart';
import '../../data/repositories/ledger_repository.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/carnet_ui.dart';
import '../widgets/dashboard_widgets.dart';
import '../widgets/empty_state.dart';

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
  final _searchCtrl = TextEditingController();
  List<Ledger> _ledgers = [];
  Map<int, double> _balances = {};
  Map<int, double> _expenses = {};
  bool _loading = true;
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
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
      setState(() {
        _ledgers = ledgers;
        _balances = balances;
        _expenses = expenses;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showError(context, l10n.genericError(e));
    }
  }

  List<Ledger> get _filtered {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return _ledgers;
    return _ledgers.where((l) {
      return l.name.toLowerCase().contains(query) ||
          (l.description ?? '').toLowerCase().contains(query);
    }).toList();
  }

  Future<void> _addLedger() async {
    HapticFeedback.lightImpact();
    final result = await context.push('/add-ledger', extra: {'ledger': null});
    if (result == true && mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    final currency = context.watch<CurrencyProvider>().symbol;
    final filtered = _filtered;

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
                padding: const EdgeInsets.only(bottom: 28),
                children: [
                  PageHeader(
                    eyebrow: l10n.library,
                    title: l10n.myLedgers,
                    actions: [
                      if (_ledgers.isNotEmpty)
                        StatusPill(
                          label: '${_ledgers.length}',
                          color: palette.ink3,
                        ),
                      HeaderIconButton(
                        icon: Icons.add_rounded,
                        tooltip: l10n.newLedger,
                        emphasized: true,
                        onTap: _addLedger,
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (value) => setState(() => _query = value),
                      textInputAction: TextInputAction.search,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: palette.ink,
                        fontSize: 12.5,
                      ),
                      decoration: InputDecoration(
                        hintText: l10n.searchLedger,
                        prefixIcon:
                            const Icon(Icons.search_rounded, size: 19),
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.close_rounded, size: 17),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  setState(() => _query = '');
                                },
                              ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _buildBody(
                      l10n,
                      currency,
                      filtered,
                    ),
                  ),
                  if (!_loading && _ledgers.isNotEmpty && filtered.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                      child: SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: OutlinedButton.icon(
                          onPressed: _addLedger,
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: Text(l10n.newLedger),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: palette.accent,
                            side: BorderSide(
                              color: palette.accent.withValues(alpha: 0.45),
                            ),
                          ),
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

  Widget _buildBody(
    AppLocalizations l10n,
    String currency,
    List<Ledger> filtered,
  ) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 52),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_ledgers.isEmpty) {
      return EmptyState(
        icon: Icons.menu_book_outlined,
        iconSize: 54,
        message: l10n.noLedgers,
        subtitle: l10n.goToLedgersTab,
        paddingTop: 24,
        actionLabel: l10n.newLedger,
        actionIcon: Icons.add_rounded,
        onAction: _addLedger,
      );
    }
    if (filtered.isEmpty) {
      return EmptyState(
        icon: Icons.search_off_rounded,
        iconSize: 44,
        message: l10n.noSearchResults,
        subtitle: l10n.searchLedger,
        paddingTop: 34,
      );
    }

    return Column(
      children: filtered.asMap().entries.map((entry) {
        final l = entry.value;
        final i = entry.key;
        return RepaintBoundary(
          key: ValueKey('ledger-card-${l.id}'),
          child: StaggeredFadeIn(
            index: i.clamp(0, 8),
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
                  final result =
                      await context.push('/ledger-detail', extra: l);
                  if (result == true && mounted) {
                    _load();
                    showSuccess(context, l10n.ledgerDeleted);
                  }
                },
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
