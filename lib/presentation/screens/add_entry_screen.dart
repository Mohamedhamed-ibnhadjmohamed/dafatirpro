import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/entry_categories.dart';
import '../../core/feedback_helper.dart';
import '../../data/models/entry.dart';
import '../../data/repositories/entry_repository.dart';
import '../../data/services/notification_service.dart';
import '../../l10n/app_localizations.dart';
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
  final _repo = EntryRepository();

  static const _frequencies = RecurrenceFrequency.values;

  bool get _isEditing => widget.entry != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final e = widget.entry!;
      _type = e.type;
      _amountCtrl.text = e.amount.toStringAsFixed(2);
      _descCtrl.text = e.description ?? '';
      _selectedDate = e.date;
      _isRecurring = e.isRecurring;
      _frequency = e.frequency ?? RecurrenceFrequency.monthly;
      _category = e.category;
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _loading = true);
    try {
      if (_isEditing) {
        final e = widget.entry!;
        final updated = e.copyWith(
          type: _type,
          category: _category,
          amount: double.parse(
            _amountCtrl.text
              .replaceAll(' ', '')
              .replaceAll(RegExp(r',(?=\d{3})'), '')
              .replaceAll(',', '.'),
          ),
          description: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
          date: _selectedDate,
          isRecurring: _isRecurring,
          frequency: _isRecurring ? _frequency : null,
          updatedAt: DateTime.now(),
        );
        await _repo.updateEntry(updated);
        if (!_isRecurring) {
          await NotificationService.instance.cancel(e.id!);
        } else {
          await _scheduleNotification(updated.id!, updated.type, updated.amount, updated.description, _frequency);
        }
        if (!mounted) return;
        showSuccess(context, l10n.entryUpdated);
      } else {
        final entry = Entry(
          ledgerId: widget.ledgerId,
          type: _type,
          category: _category,
          amount: double.parse(
            _amountCtrl.text
              .replaceAll(' ', '')
              .replaceAll(RegExp(r',(?=\d{3})'), '')
              .replaceAll(',', '.'),
          ),
          description: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
          date: _selectedDate,
          isRecurring: _isRecurring,
          frequency: _isRecurring ? _frequency : null,
        );
        final id = await _repo.insertEntry(entry);
        await _scheduleNotification(id, _type, entry.amount, entry.description, _frequency);
        if (!mounted) return;
        showSuccess(context, l10n.entryAdded);
      }
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      showError(context, l10n.genericError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _scheduleNotification(int id, EntryType type, double amount, String? desc, RecurrenceFrequency freq) async {
    if (!_isRecurring) return;
    await NotificationService.instance.scheduleRecurring(
      entryId: id,
      title: type == EntryType.income ? 'Revenu récurrent' : 'Dépense récurrente',
      body: '${amount.toStringAsFixed(2)} DT${desc != null ? ' - $desc' : ''}',
      frequency: freq,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isIncome = _type == EntryType.income;
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(_isEditing ? l10n.editEntry : l10n.newEntry),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTypeToggle(),
              const SizedBox(height: 16),
              _buildCategoryGrid(),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: TextStyle(color: cs.onSurface, fontSize: 28, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
                validator: (v) {
                  if (v == null || v.isEmpty) return l10n.amountRequired;
                  final val = double.tryParse(v.replaceAll(',', '.'));
                  if (val == null || val <= 0) return l10n.invalidAmount;
                  return null;
                },
                decoration: InputDecoration(
                  hintText: '0.00',
                  hintStyle: TextStyle(color: cs.onSurface.withValues(alpha: 0.24), fontSize: 28),
                  suffixText: 'DT',
                  suffixStyle: TextStyle(color: isIncome ? AppColors.success : AppColors.danger, fontSize: 20, fontWeight: FontWeight.bold),
                  filled: true,
                  fillColor: cs.surface,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.lg), borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    borderSide: BorderSide(color: isIncome ? AppColors.success : AppColors.danger),
                  ),
                  errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.lg), borderSide: const BorderSide(color: AppColors.danger)),
                  focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.lg), borderSide: const BorderSide(color: AppColors.danger)),
                ),
              ),
              const SizedBox(height: 16),
              AppTextField(label: l10n.ledgerDesc, controller: _descCtrl, prefixIcon: Icons.notes),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(14)),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.calendar_today, color: cs.onSurface.withValues(alpha: 0.6)),
                  title: Text(
                    '${_selectedDate.day.toString().padLeft(2, '0')}/${_selectedDate.month.toString().padLeft(2, '0')}/${_selectedDate.year}',
                    style: TextStyle(color: cs.onSurface),
                  ),
                  trailing: Text(l10n.selectDate, style: TextStyle(color: cs.secondary)),
                  onTap: () async {
                    final picked = await showDatePicker(context: context, initialDate: _selectedDate, firstDate: DateTime(2000), lastDate: DateTime(2100));
                    if (picked != null) setState(() => _selectedDate = picked);
                  },
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(14)),
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.recurring),
                  value: _isRecurring,
                  onChanged: (v) => setState(() => _isRecurring = v),
                  activeTrackColor: cs.secondary.withValues(alpha: 0.4),
                  activeThumbColor: cs.secondary,
                ),
              ),
              if (_isRecurring) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(14)),
                  child: DropdownButtonFormField<RecurrenceFrequency>(
                    initialValue: _frequency,
                    decoration: InputDecoration(labelText: l10n.frequency, border: InputBorder.none),
                    items: _frequencies.map((f) {
                      final label = switch (f) {
                        RecurrenceFrequency.daily => l10n.daily,
                        RecurrenceFrequency.weekly => l10n.weekly,
                        RecurrenceFrequency.monthly => l10n.monthly,
                        RecurrenceFrequency.yearly => l10n.yearly,
                      };
                      return DropdownMenuItem(value: f, child: Text(label));
                    }).toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _frequency = v);
                    },
                  ),
                ),
              ],
              const SizedBox(height: 36),
              PrimaryButton(
                label: _isEditing ? l10n.saveChanges : (isIncome ? l10n.saveIncome : l10n.saveExpense),
                onPressed: _save,
                isLoading: _loading,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeToggle() {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final isIncome = _type == EntryType.income;
    return Container(
      decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _type = EntryType.income),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(color: isIncome ? AppColors.success : Colors.transparent, borderRadius: BorderRadius.circular(14)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.arrow_upward_rounded, color: isIncome ? Colors.white : cs.onSurface.withValues(alpha: 0.38), size: 18),
                    const SizedBox(width: 6),
                    Text(l10n.income, style: TextStyle(color: isIncome ? Colors.white : cs.onSurface.withValues(alpha: 0.38), fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _type = EntryType.expense),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(color: !isIncome ? AppColors.danger : Colors.transparent, borderRadius: BorderRadius.circular(14)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.arrow_downward_rounded, color: !isIncome ? Colors.white : cs.onSurface.withValues(alpha: 0.38), size: 18),
                    const SizedBox(width: 6),
                    Text(l10n.expense, style: TextStyle(color: !isIncome ? Colors.white : cs.onSurface.withValues(alpha: 0.38), fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryGrid() {
    final cs = Theme.of(context).colorScheme;
    final lang = Localizations.localeOf(context).languageCode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Catégorie', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: cs.onSurface.withValues(alpha: 0.6))),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: EntryCategory.all.map((cat) {
            final catType = cat.defaultType;
            final selected = _category == cat.key;
            return GestureDetector(
              onTap: () {
                setState(() {
                  if (selected) {
                    _category = null;
                  } else {
                    _category = cat.key;
                    if (_type.name != catType) {
                      _type = EntryType.values.firstWhere((t) => t.name == catType);
                    }
                  }
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: selected ? cat.color.withValues(alpha: 0.15) : cs.surfaceContainerHighest.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: selected ? cat.color : Colors.transparent, width: 1.5),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(cat.icon, size: 16, color: selected ? cat.color : cs.onSurface.withValues(alpha: 0.5)),
                    const SizedBox(width: 6),
                    Text(cat.localizedName(lang), style: TextStyle(fontSize: 13, fontWeight: selected ? FontWeight.w600 : FontWeight.normal, color: selected ? cat.color : cs.onSurface.withValues(alpha: 0.7))),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
