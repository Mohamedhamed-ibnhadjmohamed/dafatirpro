import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../core/currency_provider.dart';
import '../../core/entry_categories.dart';
import '../../core/feedback_helper.dart';
import '../../core/formatters.dart';
import '../../data/models/entry.dart';
import '../../data/repositories/entry_repository.dart';
import '../../data/repositories/ledger_repository.dart';
import '../../data/services/notification_service.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/carnet_ui.dart';
import '../widgets/dashboard_widgets.dart';

class AddEntryScreen extends StatefulWidget {
  final int ledgerId;
  final Entry? entry;

  const AddEntryScreen({super.key, required this.ledgerId, this.entry});

  @override
  State<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends State<AddEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  bool _loading = false;
  EntryType _type = EntryType.income;
  DateTime _selectedDate = DateTime.now();
  bool _isRecurring = false;
  RecurrenceFrequency _frequency = RecurrenceFrequency.monthly;
  String? _category;
  String? _ledgerName;
  final _repo = EntryRepository();
  final _ledgerRepo = LedgerRepository();

  static const _frequencies = RecurrenceFrequency.values;

  bool get _isEditing => widget.entry != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final e = widget.entry!;
      _type = e.type;
      _amountCtrl.text = e.amount.toStringAsFixed(2).replaceAll('.', ',');
      _descCtrl.text = e.description ?? '';
      _selectedDate = e.date;
      _isRecurring = e.isRecurring;
      _frequency = e.frequency ?? RecurrenceFrequency.monthly;
      _category = e.category;
    }
    _loadLedgerName();
  }

  Future<void> _loadLedgerName() async {
    final ledger = await _ledgerRepo.getLedgerById(widget.ledgerId);
    if (ledger != null && mounted) {
      setState(() => _ledgerName = ledger.name);
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  double _parseAmount(String raw) {
    final cleaned = raw
        .replaceAll(' ', '')
        .replaceAll('\u00A0', '')
        .replaceAll(RegExp(r',(?=\d{3})'), '')
        .replaceAll(',', '.');
    return double.parse(cleaned);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    final currency = context.read<CurrencyProvider>().symbol;
    setState(() => _loading = true);
    try {
      if (_isEditing) {
        final e = widget.entry!;
        final updated = e.copyWith(
          type: _type,
          category: _category,
          amount: _parseAmount(_amountCtrl.text),
          description:
              _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
          date: _selectedDate,
          isRecurring: _isRecurring,
          frequency: _isRecurring ? _frequency : null,
          updatedAt: DateTime.now(),
        );
        await _repo.updateEntry(updated);
        if (!_isRecurring) {
          await NotificationService.instance.cancel(e.id!);
        } else {
          await _scheduleNotification(
            updated.id!,
            updated.type,
            updated.amount,
            updated.description,
            _frequency,
            currency,
            l10n,
          );
        }
        if (!mounted) return;
        showSuccess(context, l10n.entryUpdated);
      } else {
        final entry = Entry(
          ledgerId: widget.ledgerId,
          type: _type,
          category: _category,
          amount: _parseAmount(_amountCtrl.text),
          description:
              _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
          date: _selectedDate,
          isRecurring: _isRecurring,
          frequency: _isRecurring ? _frequency : null,
        );
        final id = await _repo.insertEntry(entry);
        await _scheduleNotification(
          id,
          _type,
          entry.amount,
          entry.description,
          _frequency,
          currency,
          l10n,
        );
        if (!mounted) return;
        showSuccess(context, l10n.entryAdded);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      showError(context, l10n.genericError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _scheduleNotification(
    int id,
    EntryType type,
    double amount,
    String? desc,
    RecurrenceFrequency freq,
    String currency,
    AppLocalizations l10n,
  ) async {
    if (!_isRecurring) return;
    await NotificationService.instance.scheduleRecurring(
      entryId: id,
      title: type == EntryType.income
          ? l10n.recurringIncomeNotification
          : l10n.recurringExpenseNotification,
      body:
          '${moneyWithCurrency(amount, currency)}${desc != null ? ' - $desc' : ''}',
      frequency: freq,
    );
  }

  String _frequencyLabel(AppLocalizations l10n, RecurrenceFrequency frequency) {
    return switch (frequency) {
      RecurrenceFrequency.daily => l10n.daily,
      RecurrenceFrequency.weekly => l10n.weekly,
      RecurrenceFrequency.monthly => l10n.monthly,
      RecurrenceFrequency.yearly => l10n.yearly,
    };
  }

  Future<void> _pickFrequency(AppLocalizations l10n) async {
    final palette = context.palette;
    final picked = await showCarnetSheet<RecurrenceFrequency>(
      context,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.frequency,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              for (final frequency in _frequencies)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: CarnetMenuRow(
                    icon: Icons.event_repeat_rounded,
                    label: _frequencyLabel(l10n, frequency),
                    onTap: () => popCarnetSheet(context, frequency),
                    trailing: frequency == _frequency
                        ? Icon(
                            Icons.check_rounded,
                            size: 19,
                            color: palette.accent,
                          )
                        : null,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null && mounted) {
      setState(() => _frequency = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    final isIncome = _type == EntryType.income;
    final currency = context.watch<CurrencyProvider>().symbol;

    return Scaffold(
      backgroundColor: palette.paper,
      appBar: AppBar(
        toolbarHeight: 66,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _isEditing ? l10n.editEntry : l10n.newEntry,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (_ledgerName != null) ...[
              const SizedBox(height: 2),
              Text(
                _ledgerName!,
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
      ),
      body: Form(
        key: _formKey,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: [
                _buildTypeToggle(l10n),
                const SizedBox(height: 13),
                _buildAmountBox(l10n, isIncome, currency),
                const SizedBox(height: 15),
                _buildCategoryTitle(l10n),
                _buildCategoryGrid(l10n),
                const SizedBox(height: 15),
                _buildMetaFields(l10n),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: palette.card,
          border: Border(top: BorderSide(color: palette.rule)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
            child: PrimaryButton(
              label: _isEditing
                  ? l10n.saveChanges
                  : (isIncome ? l10n.saveIncome : l10n.saveExpense),
              onPressed: _save,
              isLoading: _loading,
              icon: Icons.check_rounded,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTypeToggle(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: context.palette.paperDeep,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: _TypeTab(
              label: l10n.expense,
              icon: Icons.arrow_upward_rounded,
              active: _type == EntryType.expense,
              color: context.palette.brick,
              onTap: () => setState(() => _type = EntryType.expense),
            ),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: _TypeTab(
              label: l10n.income,
              icon: Icons.arrow_downward_rounded,
              active: _type == EntryType.income,
              color: context.palette.forest,
              onTap: () => setState(() => _type = EntryType.income),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmountBox(
    AppLocalizations l10n,
    bool isIncome,
    String currency,
  ) {
    final palette = context.palette;
    final color = isIncome ? palette.forest : palette.brick;

    return CarnetCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.amount.toUpperCase(),
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: palette.ink3,
                        fontSize: 10,
                        letterSpacing: 1.3,
                      ),
                ),
              ),
              Text(
                isIncome ? l10n.income : l10n.expense,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: color,
                      fontSize: 10,
                      letterSpacing: 0.8,
                    ),
              ),
            ],
          ),
          TextFormField(
            controller: _amountCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.next,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,\s]')),
            ],
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  color: color,
                  fontSize: 42,
                  height: 1.15,
                ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return l10n.amountRequired;
              try {
                final value = _parseAmount(v);
                if (value <= 0) return l10n.invalidAmount;
              } catch (_) {
                return l10n.invalidAmount;
              }
              return null;
            },
            decoration: InputDecoration(
              hintText: '0,00',
              hintStyle: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: palette.ink3.withValues(alpha: 0.35),
                    fontSize: 42,
                    height: 1.15,
                  ),
              suffixText: currency,
              suffixStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: palette.ink3,
                    fontSize: 13,
                  ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              contentPadding: EdgeInsets.zero,
              isDense: true,
            ),
          ),
          Text(
            l10n.tapToEnterAmount,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: palette.ink3,
                  fontSize: 10,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTitle(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Text(
              l10n.category,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          Text(
            l10n.chooseOne,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: context.palette.ink3,
                  fontSize: 10,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryGrid(AppLocalizations l10n) {
    final lang = Localizations.localeOf(context).languageCode;
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 7.0;
        final tileWidth = (constraints.maxWidth - gap * 2) / 3;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: EntryCategory.all.map((cat) {
            final selected = _category == cat.key;
            return SizedBox(
              width: tileWidth,
              child: _CategoryTile(
                icon: cat.icon,
                label: cat.localizedName(lang),
                color: cat.color,
                selected: selected,
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() {
                    if (selected) {
                      _category = null;
                    } else {
                      _category = cat.key;
                      if (_type.name != cat.defaultType) {
                        _type = EntryType.values.firstWhere(
                          (t) => t.name == cat.defaultType,
                        );
                      }
                    }
                  });
                },
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildMetaFields(AppLocalizations l10n) {
    final palette = context.palette;
    final dateLabel =
        '${_selectedDate.day.toString().padLeft(2, '0')}/${_selectedDate.month.toString().padLeft(2, '0')}/${_selectedDate.year}';

    return CarnetGroup(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
          child: Row(
            children: [
              IconBadge(
                icon: Icons.edit_outlined,
                color: palette.ink2,
                size: 32,
                iconSize: 16,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: _descCtrl,
                  textInputAction: TextInputAction.done,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontSize: 12.5,
                      ),
                  decoration: InputDecoration(
                    labelText: l10n.description,
                    labelStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: palette.ink3,
                          fontSize: 11,
                        ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
        CarnetMenuRow(
          icon: Icons.calendar_today_outlined,
          label: l10n.date,
          value: dateLabel,
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: _selectedDate,
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
            );
            if (picked != null) setState(() => _selectedDate = picked);
          },
        ),
        CarnetMenuRow(
          icon: Icons.repeat_rounded,
          label: l10n.repeat,
          onTap: () => setState(() => _isRecurring = !_isRecurring),
          trailing: Switch.adaptive(
            value: _isRecurring,
            onChanged: (v) => setState(() => _isRecurring = v),
          ),
        ),
        if (_isRecurring)
          CarnetMenuRow(
            icon: Icons.schedule_rounded,
            label: l10n.frequency,
            value: _frequencyLabel(l10n, _frequency),
            onTap: () => _pickFrequency(l10n),
          ),
      ],
    );
  }
}

class _TypeTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final Color color;
  final VoidCallback onTap;

  const _TypeTab({
    required this.label,
    required this.icon,
    required this.active,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: active ? palette.card : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: active ? palette.rule : Colors.transparent),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 48,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: active ? color : palette.ink3),
              const SizedBox(width: 6),
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: active ? color : palette.ink3,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: selected ? palette.accentSoft : palette.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(13),
        side: BorderSide(
          color: selected ? palette.accent : palette.rule,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 62,
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      icon,
                      size: 17,
                      color: selected ? palette.accentInk : color,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: selected
                                ? palette.accentInk
                                : palette.ink2,
                            fontSize: 10,
                            letterSpacing: 0,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ],
                ),
              ),
              if (selected)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    width: 13,
                    height: 13,
                    decoration: BoxDecoration(
                      color: palette.accent,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: palette.accentSoft,
                        width: 2.5,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
