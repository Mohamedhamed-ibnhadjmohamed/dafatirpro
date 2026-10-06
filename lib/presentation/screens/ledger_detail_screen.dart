import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../core/entry_categories.dart';
import '../../core/responsive.dart';
import '../../core/staggered_animation.dart';
import '../../core/feedback_helper.dart';
import '../../data/models/entry.dart';
import '../../data/models/ledger.dart';
import '../../data/repositories/entry_repository.dart';
import '../../data/repositories/ledger_repository.dart';
import '../../data/services/export_service.dart';
import '../widgets/dashboard_widgets.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/confirm_dialog.dart';
import '../../core/currency_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/app_filter_chip.dart';
import '../widgets/ledger_header.dart';
import '../widgets/shimmer_fab.dart';
import '../../data/services/notification_service.dart';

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
  final List<Entry> _entries = [];
  final _scrollCtrl = ScrollController();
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
    _scrollCtrl.addListener(_onScroll);
    _searchCtrl.addListener(_onSearchChanged);
    _loadInitial();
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
    final lid = widget.ledger.id;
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
        widget.ledger.id!,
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
      if (_filterCategory != 'all' && e.category != _filterCategory) return false;
      if (query.isNotEmpty) {
        final descMatch = e.description?.toLowerCase().contains(query) ?? false;
        final amountMatch = e.amount.toString().contains(query);
        final dateMatch = '${e.date.year}-${e.date.month.toString().padLeft(2, '0')}-${e.date.day.toString().padLeft(2, '0')}'.contains(query);
        if (!descMatch && !amountMatch && !dateMatch) return false;
      }
      return true;
    }).toList();
  }

  /// Met à jour l'état du filtrage.
  void _applyFilters() {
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
    final lid = widget.ledger.id;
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

  @override
  Widget build(BuildContext context) {
    final padding = responsivePadding(context);
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final filtered = _filteredEntries;
    final currency = context.watch<CurrencyProvider>().symbol;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(widget.ledger.name),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          _buildAppBarActions(context),
        ],
      ),
      floatingActionButton: ShimmerFab(
        child: FloatingActionButton.extended(
          onPressed: () async {
            HapticFeedback.lightImpact();
            final lid = widget.ledger.id;
            if (lid == null) return;
            final result = await context.push(
              '/add-entry',
              extra: {'ledgerId': lid, 'entry': null},
            );
            if (result == true) _refresh();
          },
          icon: const Icon(Icons.add),
          label: Text(l10n.newEntry),
          backgroundColor: cs.secondary,
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async => _refresh(),
              child: ListView(
                controller: _scrollCtrl,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.only(
                  left: padding.left,
                  right: padding.right,
                  top: padding.top,
                  bottom: 80,
                ),
                children: [
                  // En-tête du cahier avec solde et budget
                  RepaintBoundary(
                    child: LedgerHeader(
                      ledger: widget.ledger,
                      balance: _balance,
                      income: _income,
                      expense: _expense,
                      currency: currency,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildSearchField(),
                  const SizedBox(height: 10),
                  _buildFilterChips(),
                  const SizedBox(height: 12),
                  // Compteur d'écritures filtrées
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.entries,
                        style: TextStyle(
                          fontSize: responsiveFontSize(
                            context,
                            mobile: 18,
                            tablet: 20,
                          ),
                          fontWeight: FontWeight.bold,
                          color: cs.onSurface,
                        ),
                      ),
                      Text(
                        '${filtered.length} ${l10n.outOf} $_totalCount',
                        style: TextStyle(
                          color: cs.onSurface.withValues(alpha: 0.54),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildEntryList(filtered),
                ],
              ),
            ),
    );
  }

  /// Change le filtre de type sélectionné.
  void _onFilterChanged(String value) {
    setState(() => _filterType = _filterType == value ? 'all' : value);
    _applyFilters();
  }

  /// Change le filtre de catégorie sélectionné.
  void _onCategoryFilterChanged(String value) {
    setState(() {
      _filterCategory = value;
      if (value == 'all') _filterType = 'all';
    });
    _applyFilters();
  }

  /// Exporte les écritures au format CSV.
  Future<void> _exportCsv(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final lid = widget.ledger.id;
    if (lid == null) return;
    try {
      final entries = await _repo.getEntriesByLedger(lid);
      if (entries.isEmpty) {
        if (!context.mounted) return;
        showError(context, l10n.noEntriesToExport);
        return;
      }
      await ExportService.shareCsv(entries, widget.ledger.name);
    } catch (e) {
      if (!context.mounted) return;
      showError(context, l10n.genericError(e));
    }
  }

  /// Exporte les écritures au format PDF.
  Future<void> _exportPdf(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final cur = context.read<CurrencyProvider>().symbol;
    final lid = widget.ledger.id;
    if (lid == null) return;
    try {
      final entries = await _repo.getEntriesByLedger(lid);
      await ExportService.sharePdf(
        ledger: widget.ledger,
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
      final lid = widget.ledger.id;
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
  Future<void> _deleteLedger(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.deleteLedger,
      message: l10n.confirmDeleteLedger(widget.ledger.name),
      confirmLabel: l10n.delete,
      cancelLabel: l10n.cancel,
    );
    if (confirmed == true) {
      try {
        final repo = LedgerRepository();
        final lid = widget.ledger.id;
        if (lid == null) return;
        await repo.deleteLedger(lid);
        if (!context.mounted) return;
        // ✅ Pop en premier, puis snackbar sur le contexte parent
        context.pop(true);
      } catch (e) {
        if (!context.mounted) return;
        showError(context, l10n.genericError(e));
      }
    }
  }

  Widget _buildAppBarActions(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert),
      onSelected: (value) async {
        switch (value) {
          case 'edit':
            final result = await context.push(
              '/add-ledger',
              extra: {'ledger': widget.ledger},
            );
            if (result == true) _refresh();
          case 'delete':
            _deleteLedger(context);
          case 'export_csv':
            _exportCsv(context);
          case 'export_pdf':
            _exportPdf(context);
          case 'import_csv':
            _importCsv(context);
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'edit',
          child: ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: Text(l10n.edit),
            dense: true,
            contentPadding: EdgeInsets.zero,
          ),
        ),
        PopupMenuItem(
          value: 'delete',
          child: ListTile(
            leading: const Icon(Icons.delete_outline, color: Colors.red),
            title: Text(l10n.delete, style: TextStyle(color: Colors.red)),
            dense: true,
            contentPadding: EdgeInsets.zero,
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'export_csv',
          child: ListTile(
            leading: const Icon(Icons.file_download_outlined),
            title: Text(l10n.exportCsv),
            dense: true,
            contentPadding: EdgeInsets.zero,
          ),
        ),
        PopupMenuItem(
          value: 'export_pdf',
          child: ListTile(
            leading: const Icon(Icons.picture_as_pdf_outlined),
            title: Text(l10n.exportPdf),
            dense: true,
            contentPadding: EdgeInsets.zero,
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'import_csv',
          child: ListTile(
            leading: const Icon(Icons.file_upload_outlined),
            title: Text(l10n.importCsv),
            dense: true,
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchField() {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return TextField(
      controller: _searchCtrl,
      style: TextStyle(color: cs.onSurface),
      decoration: InputDecoration(
        hintText: l10n.search,
        prefixIcon: Icon(
          Icons.search,
          color: cs.onSurface.withValues(alpha: 0.5),
        ),
        suffixIcon: _searchCtrl.text.isNotEmpty
            ? IconButton(
                icon: Icon(
                  Icons.clear,
                  color: cs.onSurface.withValues(alpha: 0.5),
                ),
                onPressed: () {
                  _searchCtrl.clear();
                  _applyFilters();
                },
              )
            : null,
        filled: true,
        fillColor: cs.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          AppFilterChip(
            label: l10n.all,
            value: 'all',
            color: AppColors.primary,
            selected: _filterCategory,
            onChanged: _onCategoryFilterChanged,
          ),
          AppFilterChip(
            label: l10n.incomes,
            value: 'income',
            color: AppColors.success,
            selected: _filterType,
            onChanged: _onFilterChanged,
          ),
          AppFilterChip(
            label: l10n.expenses,
            value: 'expense',
            color: AppColors.danger,
            selected: _filterType,
            onChanged: _onFilterChanged,
          ),
          ...EntryCategory.all.map((cat) => AppFilterChip(
            label: cat.localizedName(lang),
            value: cat.key,
            color: cat.color,
            selected: _filterCategory,
            onChanged: _onCategoryFilterChanged,
          )),
        ],
      ),
    );
  }

  Widget _buildEntryList(List<Entry> filtered) {
    final l10n = AppLocalizations.of(context);
    final currency = context.watch<CurrencyProvider>().symbol;
    return Column(
      children: [
        if (filtered.isEmpty)
          EmptyState(
            icon: Icons.inbox_outlined,
            iconSize: 56,
            message: l10n.noEntries,
            paddingTop: 40,
          )
        else
          ...filtered.asMap().entries.map((e) {
            final entry = e.value;
            return RepaintBoundary(
              key: ValueKey('entry-${entry.id}'),
              child: StaggeredFadeIn(
                index: e.key,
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
          }),
        if (_loadingMore)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ),
      ],
    );
  }
}
