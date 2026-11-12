import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../core/currency_provider.dart';
import '../../core/entry_categories.dart';
import '../../core/feedback_helper.dart';
import '../../core/staggered_animation.dart';
import '../../data/models/entry.dart';
import '../../data/models/ledger.dart';
import '../../data/repositories/entry_repository.dart';
import '../../data/repositories/ledger_repository.dart';
import '../../data/services/export_service.dart';
import '../../data/services/notification_service.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/app_filter_chip.dart';
import '../widgets/carnet_ui.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/dashboard_widgets.dart';
import '../widgets/empty_state.dart';
import '../widgets/ledger_header.dart';

/// Écran de détail d'un cahier : liste des écritures avec pagination, filtre et recherche.
class LedgerDetailScreen extends StatefulWidget {
  final Ledger ledger;
  const LedgerDetailScreen({super.key, required this.ledger});
  @override
  State<LedgerDetailScreen> createState() => _LedgerDetailScreenState();
}

/// État interne de l'écran de détail d'un cahier.
class _LedgerDetailScreenState extends State<LedgerDetailScreen> {
  final _repo = EntryRepository();
  final _ledgerRepo = LedgerRepository();
  final List<Entry> _entries = [];
  final _scrollCtrl = ScrollController();
  late Ledger _ledger;
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  int _offset = 0;
  double _balance = 0;
  double _income = 0;
  double _expense = 0;
  int _totalCount = 0;

  final _searchCtrl = TextEditingController();
  String _filterType = 'all';
  String _filterCategory = 'all';
  bool _isFiltered = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _ledger = widget.ledger;
    _scrollCtrl.addListener(_onScroll);
    _searchCtrl.addListener(_onSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadInitial();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  /// Déclenche le chargement de plus d'écritures quand on atteint le bas de la liste.
  void _onScroll() {
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent - 300) {
      _loadMore();
    }
  }

  /// Applique les filtres avec debounce de 300ms.
  void _onSearchChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _applyFilters);
  }

  /// Charge les données initiales : soldes, total, et première page d'écritures.
  Future<void> _loadInitial() async {
    final l10n = AppLocalizations.of(context);
    final lid = _ledger.id;
    if (lid == null) return;
    setState(() => _loading = true);
    try {
      _balance = await _repo.getBalanceByLedger(lid);
      _income = await _repo.getIncomeByLedger(lid);
      _expense = await _repo.getExpenseByLedger(lid);
      _totalCount = await _repo.getEntriesCountByLedger(lid);
      final entries = await _repo.getEntriesByLedgerPaginated(
        lid,
        limit: EntryRepository.pageSize,
        offset: 0,
      );
      if (!mounted) return;
      setState(() {
        _entries
          ..clear()
          ..addAll(entries);
        _offset = entries.length;
        _hasMore = entries.length >= EntryRepository.pageSize;
        _loading = false;
      });
      _applyFilters();
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showError(context, l10n.genericError(e));
    }
  }

  /// Charge la page suivante d'écritures (pagination infinie).
  Future<void> _loadMore() async {
    final l10n = AppLocalizations.of(context);
    if (_loadingMore || !_hasMore || _isFiltered) return;
    setState(() => _loadingMore = true);
    try {
      final more = await _repo.getEntriesByLedgerPaginated(
        _ledger.id!,
        limit: EntryRepository.pageSize,
        offset: _offset,
      );
      if (!mounted) return;
      setState(() {
        _entries.addAll(more);
        _offset += more.length;
        _hasMore = more.length >= EntryRepository.pageSize;
        _loadingMore = false;
      });
      _applyFilters();
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingMore = false);
      showError(context, l10n.genericError(e));
    }
  }

  /// Filtre les écritures selon la recherche textuelle et le type sélectionné.
  List<Entry> get _filteredEntries {
    if (!_isFiltered) return _entries;
    final query = _searchCtrl.text.toLowerCase();
    return _entries.where((e) {
      if (_filterType != 'all' && e.type.name != _filterType) return false;
      if (_filterCategory != 'all' && e.category != _filterCategory) {
        return false;
      }
      if (query.isNotEmpty) {
        final descMatch = e.description?.toLowerCase().contains(query) ?? false;
        final amountMatch = e.amount.toString().contains(query);
        final dateMatch =
            '${e.date.year}-${e.date.month.toString().padLeft(2, '0')}-${e.date.day.toString().padLeft(2, '0')}'
                .contains(query);
        if (!descMatch && !amountMatch && !dateMatch) return false;
      }
      return true;
    }).toList();
  }

  /// Met à jour l'état du filtrage.
  void _applyFilters() {
    if (!mounted) return;
    final hasQuery = _searchCtrl.text.isNotEmpty;
    final hasFilter = _filterType != 'all' || _filterCategory != 'all';
    setState(() => _isFiltered = hasQuery || hasFilter);
  }

  /// Réinitialise et recharge toutes les données.
  Future<void> _refresh() async {
    setState(() {
      _loading = true;
      _offset = 0;
      _hasMore = true;
      _entries.clear();
    });
    await _loadInitial();
  }

  /// Navigue vers l'écran d'édition d'une écriture.
  Future<void> _editEntry(Entry entry) async {
    final lid = _ledger.id;
    if (lid == null) return;
    final result = await context.push(
      '/add-entry',
      extra: {'ledgerId': lid, 'entry': entry},
    );
    if (result == true) _refresh();
  }

  /// Supprime une écriture par son identifiant.
  Future<void> _deleteEntry(int id) async {
    final l10n = AppLocalizations.of(context);
    try {
      await _repo.deleteEntry(id);
      await NotificationService.instance.cancel(id);
      if (!mounted) return;
      showSuccess(context, l10n.entryDeleted);
      _refresh();
    } catch (e) {
      if (!mounted) return;
      showError(context, l10n.genericError(e));
    }
  }

  Future<void> _addEntry() async {
    final lid = _ledger.id;
    if (lid == null) return;
    HapticFeedback.lightImpact();
    final result = await context.push(
      '/add-entry',
      extra: {'ledgerId': lid, 'entry': null},
    );
    if (result == true) _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    final filtered = _filteredEntries;
    final currency = context.watch<CurrencyProvider>().symbol;

    return Scaffold(
      backgroundColor: palette.paper,
      appBar: AppBar(
        toolbarHeight: 66,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _ledger.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (_ledger.description?.trim().isNotEmpty == true) ...[
              const SizedBox(height: 2),
              Text(
                _ledger.description!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: palette.ink3,
                      fontSize: 10,
                    ),
              ),
            ],
          ],
        ),
        actions: [
          IconButton(
            tooltip: l10n.ledgerActions,
            icon: const Icon(Icons.more_horiz_rounded),
            onPressed: _showActions,
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addEntry,
        icon: const Icon(Icons.add_rounded, size: 20),
        label: Text(l10n.newEntry),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 860),
                child: RefreshIndicator(
                  onRefresh: _refresh,
                  color: palette.accent,
                  child: ListView(
                    controller: _scrollCtrl,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 104),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                        child: RepaintBoundary(
                          child: LedgerHeader(
                            ledger: _ledger,
                            balance: _balance,
                            income: _income,
                            expense: _expense,
                            currency: currency,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _buildSearchField(),
                      ),
                      const SizedBox(height: 10),
                      Padding(
                        padding: const EdgeInsets.only(left: 20),
                        child: _buildFilterChips(),
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.entries,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ),
                            Text(
                              '${filtered.length} ${l10n.outOf} $_totalCount',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: palette.ink3,
                                    fontSize: 11,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _buildEntryList(filtered, currency),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  /// Change le filtre de type sélectionné.
  void _onFilterChanged(String value) {
    setState(() {
      _filterType = _filterType == value ? 'all' : value;
      _filterCategory = 'all';
    });
    _applyFilters();
  }

  /// Change le filtre de catégorie sélectionné.
  void _onCategoryFilterChanged(String value) {
    setState(() {
      _filterCategory = _filterCategory == value ? 'all' : value;
      _filterType = 'all';
    });
    _applyFilters();
  }

  void _resetFilters() {
    setState(() {
      _filterType = 'all';
      _filterCategory = 'all';
    });
    _applyFilters();
  }

  /// Exporte les écritures au format CSV.
  Future<void> _exportCsv(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final lid = _ledger.id;
    if (lid == null) return;
    try {
      final entries = await _repo.getEntriesByLedger(lid);
      if (entries.isEmpty) {
        if (!context.mounted) return;
        showError(context, l10n.noEntriesToExport);
        return;
      }
      await ExportService.shareCsv(entries, _ledger.name);
    } catch (e) {
      if (!context.mounted) return;
      showError(context, l10n.genericError(e));
    }
  }

  /// Exporte les écritures au format PDF.
  Future<void> _exportPdf(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final cur = context.read<CurrencyProvider>().symbol;
    final lid = _ledger.id;
    if (lid == null) return;
    try {
      final entries = await _repo.getEntriesByLedger(lid);
      await ExportService.sharePdf(
        ledger: _ledger,
        entries: entries,
        balance: _balance,
        income: _income,
        expense: _expense,
        currencySymbol: cur,
      );
    } catch (e) {
      if (!context.mounted) return;
      showError(context, l10n.genericError(e));
    }
  }

  /// Importe des écritures depuis un fichier CSV.
  Future<void> _importCsv(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    try {
      final lid = _ledger.id;
      if (lid == null) return;
      final count = await ExportService.importCsv(
        ledgerId: lid,
        repo: _repo,
      );
      if (!context.mounted) return;
      if (count > 0) {
        showSuccess(context, '$count ${l10n.entriesImported}');
        _refresh();
      }
    } catch (e) {
      if (!context.mounted) return;
      showError(context, l10n.genericError(e));
    }
  }

  /// Affiche une boîte de dialogue de confirmation avant suppression.
  Future<void> _confirmDelete(int id) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.deleteTitle,
      message: l10n.confirmDeleteEntry,
      confirmLabel: l10n.delete,
      cancelLabel: l10n.cancel,
    );
    if (confirmed == true) _deleteEntry(id);
  }

  /// Supprime le cahier courant avec confirmation et retour à la liste.
  Future<void> _deleteLedger() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.deleteLedger,
      message: l10n.confirmDeleteLedger(_ledger.name),
      confirmLabel: l10n.delete,
      cancelLabel: l10n.cancel,
    );
    if (confirmed == true) {
      try {
        final lid = _ledger.id;
        if (lid == null) return;
        await _ledgerRepo.deleteLedger(lid);
        if (!mounted) return;
        context.pop(true);
      } catch (e) {
        if (!mounted) return;
        showError(context, l10n.genericError(e));
      }
    }
  }

  Future<void> _editLedger() async {
    final result = await context.push(
      '/add-ledger',
      extra: {'ledger': _ledger},
    );
    if (result == true && mounted) {
      final updated = await _ledgerRepo.getLedgerById(_ledger.id!);
      if (updated != null && mounted) {
        setState(() => _ledger = updated);
      }
    }
  }

  void _showActions() {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    showCarnetSheet(
      context,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
                child: Text(
                  _ledger.name,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              CarnetGroup(
                children: [
                  CarnetMenuRow(
                    icon: Icons.edit_outlined,
                    label: l10n.edit,
                    onTap: () {
                      popCarnetSheet(context);
                      _editLedger();
                    },
                  ),
                  CarnetMenuRow(
                    icon: Icons.file_download_outlined,
                    label: l10n.exportCsv,
                    onTap: () {
                      popCarnetSheet(context);
                      _exportCsv(context);
                    },
                  ),
                  CarnetMenuRow(
                    icon: Icons.picture_as_pdf_outlined,
                    label: l10n.exportPdf,
                    onTap: () {
                      popCarnetSheet(context);
                      _exportPdf(context);
                    },
                  ),
                  CarnetMenuRow(
                    icon: Icons.file_upload_outlined,
                    label: l10n.importCsv,
                    onTap: () {
                      popCarnetSheet(context);
                      _importCsv(context);
                    },
                  ),
                  CarnetMenuRow(
                    icon: Icons.delete_outline_rounded,
                    label: l10n.deleteLedger,
                    destructive: true,
                    onTap: () {
                      popCarnetSheet(context);
                      _deleteLedger();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 13,
                    color: palette.ink3,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      l10n.localModeHint,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: palette.ink3,
                            fontSize: 10,
                          ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    return TextField(
      controller: _searchCtrl,
      onChanged: (_) => setState(() {}),
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: palette.ink,
            fontSize: 12.5,
          ),
      decoration: InputDecoration(
        hintText: l10n.searchEntry,
        prefixIcon: const Icon(Icons.search_rounded, size: 19),
        suffixIcon: _searchCtrl.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.close_rounded, size: 17),
                onPressed: () {
                  _searchCtrl.clear();
                  _applyFilters();
                  setState(() {});
                },
              )
            : null,
        contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      ),
    );
  }

  Widget _buildFilterChips() {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final allSelected =
        _filterType == 'all' && _filterCategory == 'all' ? 'all' : '';
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(right: 20),
      child: Row(
        children: [
          AppFilterChip(
            label: l10n.allFilter,
            value: 'all',
            color: Colors.transparent,
            selected: allSelected,
            onChanged: (_) => _resetFilters(),
          ),
          AppFilterChip(
            label: l10n.incomes,
            value: 'income',
            color: context.palette.forest,
            selected: _filterType,
            onChanged: _onFilterChanged,
          ),
          AppFilterChip(
            label: l10n.expenses,
            value: 'expense',
            color: context.palette.brick,
            selected: _filterType,
            onChanged: _onFilterChanged,
          ),
          ...EntryCategory.all.map(
            (cat) => AppFilterChip(
              label: cat.localizedName(lang),
              value: cat.key,
              color: cat.color,
              selected: _filterCategory,
              onChanged: _onCategoryFilterChanged,
            ),
          ),
        ],
      ),
    );
  }

  String _dateGroupLabel(DateTime date, AppLocalizations l10n) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return l10n.today;
    if (diff == 1) return l10n.yesterday;
    if (date.year == now.year) {
      return '${date.day} ${l10n.monthName(date.month)}';
    }
    return '${date.day} ${l10n.monthName(date.month)} ${date.year}';
  }

  Widget _buildEntryList(List<Entry> filtered, String currency) {
    final l10n = AppLocalizations.of(context);
    if (filtered.isEmpty) {
      return EmptyState(
        icon: Icons.inbox_outlined,
        iconSize: 46,
        message: l10n.noEntries,
        subtitle: _isFiltered ? l10n.noSearchResults : null,
        paddingTop: 28,
        actionLabel: _entries.isEmpty ? l10n.newEntry : null,
        actionIcon: Icons.add_rounded,
        onAction: _entries.isEmpty ? _addEntry : null,
      );
    }

    final groups = <String, List<Entry>>{};
    for (final entry in filtered) {
      final label = _dateGroupLabel(entry.date, l10n);
      groups.putIfAbsent(label, () => []).add(entry);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final group in groups.entries) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 14, 4, 7),
            child: Text(
              group.key,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: context.palette.ink3,
                    fontSize: 10,
                    letterSpacing: 0.9,
                  ),
            ),
          ),
          CarnetGroup(
            children: group.value.asMap().entries.map((e) {
              final entry = e.value;
              return RepaintBoundary(
                key: ValueKey('entry-${entry.id}'),
                child: StaggeredFadeIn(
                  index: e.key.clamp(0, 7),
                  child: EntryCard(
                    type: entry.type,
                    amount: entry.amount,
                    description: entry.description,
                    category: entry.category,
                    date: entry.date,
                    isRecurring: entry.isRecurring,
                    currency: currency,
                    onEdit: () => _editEntry(entry),
                    onDelete: () {
                      final eid = entry.id;
                      if (eid != null) _confirmDelete(eid);
                    },
                  ),
                ),
              );
            }).toList(),
          ),
        ],
        if (_loadingMore)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 18),
            child: Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ),
      ],
    );
  }
}
