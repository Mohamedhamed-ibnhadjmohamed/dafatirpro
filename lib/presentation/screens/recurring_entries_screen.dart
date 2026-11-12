import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../core/currency_provider.dart';
import '../../core/feedback_helper.dart';
import '../../core/formatters.dart';
import '../../core/session_manager.dart';
import '../../data/models/entry.dart';
import '../../data/repositories/entry_repository.dart';
import '../../data/repositories/ledger_repository.dart';
import '../../data/services/notification_service.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/carnet_ui.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/empty_state.dart';

class RecurringEntriesScreen extends StatefulWidget {
  const RecurringEntriesScreen({super.key});

  @override
  State<RecurringEntriesScreen> createState() => _RecurringEntriesScreenState();
}

class _RecurringEntriesScreenState extends State<RecurringEntriesScreen> {
  final _repo = EntryRepository();
  final _ledgerRepo = LedgerRepository();
  List<Entry> _entries = [];
  Map<int, String> _ledgerNames = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  Future<void> _load() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _loading = true);
    try {
      final uid = SessionManager.instance.currentUserId ?? 0;
      final ledgers = await _ledgerRepo.getLedgersByUser(uid);
      final ledgerMap = <int, String>{};
      for (final l in ledgers) {
        if (l.id != null) ledgerMap[l.id!] = l.name;
      }
      final entries = await _repo.getRecurringEntries(uid);
      if (!mounted) return;
      setState(() {
        _entries = entries;
        _ledgerNames = ledgerMap;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showError(context, l10n.genericError(e));
    }
  }

  DateTime _nextOccurrence(Entry e) {
    final date = e.date;
    switch (e.frequency) {
      case RecurrenceFrequency.daily:
        return date.add(const Duration(days: 1));
      case RecurrenceFrequency.weekly:
        return date.add(const Duration(days: 7));
      case RecurrenceFrequency.monthly:
        final maxDay = DateTime(date.year, date.month + 2, 0).day;
        return DateTime(date.year, date.month + 1, min(date.day, maxDay));
      case RecurrenceFrequency.yearly:
        final maxDay = DateTime(date.year + 1, date.month + 1, 0).day;
        return DateTime(date.year + 1, date.month, min(date.day, maxDay));
      default:
        return date;
    }
  }

  Future<void> _deleteEntry(int id) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.deleteTitle,
      message: l10n.deleteRecurringConfirm,
      confirmLabel: l10n.delete,
      cancelLabel: l10n.cancel,
      confirmColor: context.palette.brick,
    );
    if (confirmed != true) return;
    try {
      await _repo.deleteEntry(id);
      await NotificationService.instance.cancel(id);
      if (!mounted) return;
      showSuccess(context, l10n.entryDeleted);
      _load();
    } catch (e) {
      if (!mounted) return;
      showError(context, l10n.genericError(e));
    }
  }

  String _frequencyLabel(AppLocalizations l10n, RecurrenceFrequency? freq) {
    return switch (freq) {
      RecurrenceFrequency.daily => l10n.daily,
      RecurrenceFrequency.weekly => l10n.weekly,
      RecurrenceFrequency.monthly => l10n.monthly,
      RecurrenceFrequency.yearly => l10n.yearly,
      _ => '-',
    };
  }

  String _formatNext(DateTime date, AppLocalizations l10n) {
    final sameYear = date.year == DateTime.now().year;
    return '${date.day} ${l10n.shortMonthName(date.month)}'
        '${sameYear ? '' : ' ${date.year}'}';
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    final currency = context.watch<CurrencyProvider>().symbol;

    return Scaffold(
      backgroundColor: palette.paper,
      appBar: AppBar(
        centerTitle: true,
        title: Text(l10n.recurringEntries),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: RefreshIndicator(
                  onRefresh: _load,
                  color: palette.accent,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                    children: [
                      if (_entries.isEmpty)
                        EmptyState(
                          icon: Icons.repeat_rounded,
                          iconSize: 48,
                          message: l10n.noRecurringEntries,
                          paddingTop: 80,
                        )
                      else ...[
                        CarnetCard(
                          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                          child: Row(
                            children: [
                              IconBadge(
                                icon: Icons.autorenew_rounded,
                                color: palette.accent,
                                size: 36,
                                iconSize: 18,
                              ),
                              const SizedBox(width: 11),
                              Expanded(
                                child: Text(
                                  l10n.recurringHint,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: palette.ink2,
                                        fontSize: 10.5,
                                        height: 1.45,
                                      ),
                                ),
                              ),
                              const SizedBox(width: 9),
                              StatusPill(
                                label: '${_entries.length}',
                                color: palette.accent,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        ..._entries.map(
                          (e) => Padding(
                            padding: const EdgeInsets.only(bottom: 9),
                            child: _RecurringCard(
                              entry: e,
                              ledgerName:
                                  _ledgerNames[e.ledgerId] ?? '#${e.ledgerId}',
                              frequency: _frequencyLabel(l10n, e.frequency),
                              nextLabel: _formatNext(
                                _nextOccurrence(e),
                                l10n,
                              ),
                              currency: currency,
                              onEdit: () async {
                                await context.push(
                                  '/add-entry',
                                  extra: {
                                    'ledgerId': e.ledgerId,
                                    'entry': e,
                                  },
                                );
                                if (!mounted) return;
                                _load();
                              },
                              onDelete: () {
                                final id = e.id;
                                if (id != null) _deleteEntry(id);
                              },
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

class _RecurringCard extends StatelessWidget {
  final Entry entry;
  final String ledgerName;
  final String frequency;
  final String nextLabel;
  final String currency;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _RecurringCard({
    required this.entry,
    required this.ledgerName,
    required this.frequency,
    required this.nextLabel,
    required this.currency,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final isIncome = entry.type == EntryType.income;
    final color = isIncome ? palette.forest : palette.brick;

    return CarnetCard(
      padding: EdgeInsets.zero,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 3.5, color: color),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconBadge(
                      icon: isIncome
                          ? Icons.arrow_downward_rounded
                          : Icons.arrow_upward_rounded,
                      color: color,
                      size: 38,
                      iconSize: 18,
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  ledgerName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: text.titleSmall?.copyWith(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              StatusPill(
                                label: frequency,
                                icon: Icons.repeat_rounded,
                                color: palette.accent,
                              ),
                            ],
                          ),
                          if (entry.description != null &&
                              entry.description!.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Text(
                              entry.description!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.bodySmall?.copyWith(
                                color: palette.ink3,
                                fontSize: 10.5,
                              ),
                            ),
                          ],
                          const SizedBox(height: 8),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '${isIncome ? '+' : '−'} '
                              '${formatMoney(entry.amount)} $currency',
                              style: text.titleSmall?.copyWith(
                                color: color,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Icon(
                                Icons.schedule_rounded,
                                size: 11,
                                color: palette.ink3,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  '${l10n.nextOccurrence} · $nextLabel',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: text.labelSmall?.copyWith(
                                    color: palette.ink3,
                                    fontSize: 10,
                                    letterSpacing: 0,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      padding: EdgeInsets.zero,
                      iconSize: 19,
                      icon: Icon(
                        Icons.more_vert_rounded,
                        color: palette.ink3,
                      ),
                      onSelected: (value) {
                        if (value == 'edit') onEdit();
                        if (value == 'delete') onDelete();
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: 'edit',
                          child: Text(l10n.edit),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text(
                            l10n.delete,
                            style: TextStyle(color: palette.brick),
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
