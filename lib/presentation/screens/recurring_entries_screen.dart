import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/app_theme.dart';
import '../../core/feedback_helper.dart';
import '../../core/session_manager.dart';
import '../../data/models/entry.dart';
import '../../data/repositories/entry_repository.dart';
import '../../data/repositories/ledger_repository.dart';
import '../../data/services/notification_service.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/empty_state.dart';
import '../../l10n/app_localizations.dart';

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
    _load();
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
      for (final e in entries) {
        if (e.id == null) continue;
        if (!ledgerMap.containsKey(e.ledgerId)) {
          final l = await _ledgerRepo.getLedgerById(e.ledgerId);
          if (l != null && l.id != null) ledgerMap[l.id!] = l.name;
        }
      }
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

  String _nextOccurrence(Entry e) {
    final date = e.date;
    DateTime next;
    switch (e.frequency) {
      case RecurrenceFrequency.daily:
        next = date.add(const Duration(days: 1));
      case RecurrenceFrequency.weekly:
        next = date.add(const Duration(days: 7));
      case RecurrenceFrequency.monthly: {
        final maxDay = DateTime(date.year, date.month + 2, 0).day;
        next = DateTime(date.year, date.month + 1, min(date.day, maxDay));
      }
      case RecurrenceFrequency.yearly: {
        final maxDay = DateTime(date.year + 1, date.month + 1, 0).day;
        next = DateTime(date.year + 1, date.month, min(date.day, maxDay));
      }
      default:
        return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    }
    return '${next.year}-${next.month.toString().padLeft(2, '0')}-${next.day.toString().padLeft(2, '0')}';
  }

  Future<void> _deleteEntry(int id) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.deleteTitle,
      message: l10n.deleteRecurringConfirm,
      confirmLabel: l10n.delete,
      cancelLabel: l10n.cancel,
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

  String _frequencyLabel(RecurrenceFrequency? freq) {
    final l10n = AppLocalizations.of(context);
    if (freq == null) return '-';
    return switch (freq) {
      RecurrenceFrequency.daily => l10n.daily,
      RecurrenceFrequency.weekly => l10n.weekly,
      RecurrenceFrequency.monthly => l10n.monthly,
      RecurrenceFrequency.yearly => l10n.yearly,
    };
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(title: Text(l10n.recurringEntries)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _entries.isEmpty
              ? EmptyState(icon: Icons.repeat, message: l10n.noRecurringEntries)
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: _entries.length,
                  itemBuilder: (context, index) {
                    final e = _entries[index];
                    final ledgerName = _ledgerNames[e.ledgerId] ?? '#${e.ledgerId}';
                    final isIncome = e.type == EntryType.income;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: cs.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.3)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                        child: Row(
                          children: [
                            // Type icon
                            Container(
                              width: 40, height: 40,
                              decoration: BoxDecoration(
                                color: (isIncome ? AppColors.success : AppColors.danger).withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                isIncome ? Icons.trending_up : Icons.trending_down,
                                color: isIncome ? AppColors.success : AppColors.danger,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 14),
                            // Info
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Ledger name + frequency badge
                                  Row(
                                    children: [
                                      Text(ledgerName,
                                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: cs.onSurface, height: 1.2)),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: cs.primary.withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          _frequencyLabel(e.frequency),
                                          style: TextStyle(fontSize: 11, color: cs.primary, fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  // Description
                                  if (e.description != null && e.description!.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 4),
                                      child: Text(e.description!, maxLines: 1, overflow: TextOverflow.ellipsis,
                                          style: TextStyle(fontSize: 12, color: cs.onSurface.withValues(alpha: 0.5))),
                                    ),
                                  // Amount + next occurrence
                                  Row(
                                    children: [
                                      Text(
                                        '${isIncome ? '+' : '-'} ${e.amount.toStringAsFixed(2)}',
                                        style: TextStyle(
                                          fontSize: 15, fontWeight: FontWeight.bold,
                                          color: isIncome ? AppColors.success : AppColors.danger,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Icon(Icons.schedule, size: 13, color: cs.onSurface.withValues(alpha: 0.4)),
                                      const SizedBox(width: 3),
                                      Text(
                                        '${l10n.nextOccurrence}: ${_nextOccurrence(e)}',
                                        style: TextStyle(fontSize: 11, color: cs.onSurface.withValues(alpha: 0.45)),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            // Actions
                            SizedBox(
                              width: 32,
                              child: PopupMenuButton<String>(
                                padding: EdgeInsets.zero,
                                iconSize: 20,
                                icon: Icon(Icons.more_vert, color: cs.onSurface.withValues(alpha: 0.4)),
                                onSelected: (v) async {
                                  if (v == 'edit') {
                                    await context.push('/add-entry', extra: {'ledgerId': e.ledgerId, 'entry': e});
                                    if (!mounted) return;
                                    _load();
                                  } else if (v == 'delete') {
                                    final eid = e.id;
                                    if (eid != null) await _deleteEntry(eid);
                                  }
                                },
                                itemBuilder: (_) => [
                                  PopupMenuItem(value: 'edit', child: Text(l10n.edit)),
                                  PopupMenuItem(value: 'delete', child: Text(l10n.delete, style: TextStyle(color: AppColors.danger))),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
