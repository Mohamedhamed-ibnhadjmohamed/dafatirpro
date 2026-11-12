import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../core/currency_provider.dart';
import '../../core/feedback_helper.dart';
import '../../core/formatters.dart';
import '../../core/ledger_helpers.dart';
import '../../core/session_provider.dart';
import '../../data/models/ledger.dart';
import '../../data/repositories/ledger_repository.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/carnet_ui.dart';
import '../widgets/dashboard_widgets.dart';

/// Écran de création ou de modification d'un cahier (ledger).
class AddLedgerScreen extends StatefulWidget {
  /// Si non null, on modifie un cahier existant.
  final Ledger? ledger;

  const AddLedgerScreen({super.key, this.ledger});

  @override
  State<AddLedgerScreen> createState() => _AddLedgerScreenState();
}

/// État interne de l'écran d'ajout/modification d'un cahier.
class _AddLedgerScreenState extends State<AddLedgerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _budgetCtrl = TextEditingController();
  bool _loading = false;
  final _repo = LedgerRepository();

  /// Couvertures disponibles, dans la palette chaude du carnet.
  static const List<Color> _colors = [
    Color(0xFFB4502A),
    Color(0xFF2E6B4F),
    Color(0xFFB07C22),
    Color(0xFFB04434),
    Color(0xFF7A5F8A),
    Color(0xFF4E7A6A),
    Color(0xFF241F18),
  ];

  Color _selectedColor = AppColors.primary;
  String _selectedIcon = 'wallet';

  bool get _isEditing => widget.ledger != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final l = widget.ledger!;
      _nameCtrl.text = l.name;
      _descCtrl.text = l.description ?? '';
      _budgetCtrl.text = l.budget?.toStringAsFixed(2) ?? '';
      _selectedColor = parseLedgerColor(l.color);
      _selectedIcon = l.icon;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _budgetCtrl.dispose();
    super.dispose();
  }

  double? get _budgetValue {
    final raw = _budgetCtrl.text.trim();
    if (raw.isEmpty) return null;
    final cleaned = raw
        .replaceAll(' ', '')
        .replaceAll('\u00A0', '')
        .replaceAll(',', '.');
    return double.tryParse(cleaned)?.abs();
  }

  /// Sauvegarde le cahier (création ou mise à jour) en base de données.
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _loading = true);
    try {
      if (_isEditing) {
        final l = widget.ledger!;
        final updated = l.copyWith(
          name: _nameCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          budget: _budgetValue,
          color: _selectedColor.toARGB32().toString(),
          icon: _selectedIcon,
          updatedAt: DateTime.now(),
        );
        await _repo.updateLedger(updated);
        if (!mounted) return;
        showSuccess(context, l10n.ledgerUpdated);
      } else {
        final userId = context.read<SessionProvider>().currentUserId ?? 1;
        final ledger = Ledger(
          userId: userId,
          name: _nameCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          color: _selectedColor.toARGB32().toString(),
          icon: _selectedIcon,
          createdAt: DateTime.now(),
          budget: _budgetValue,
        );
        await _repo.insertLedger(ledger);
        if (!mounted) return;
        showSuccess(context, l10n.ledgerCreated);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      showError(context, l10n.genericError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  IconData get _previewIcon =>
      ledgerIconMap[_selectedIcon] ?? Icons.menu_book_outlined;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    final currency = context.watch<CurrencyProvider>().symbol;

    return Scaffold(
      backgroundColor: palette.paper,
      appBar: AppBar(
        toolbarHeight: 64,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(_isEditing ? l10n.editLedger : l10n.newLedger),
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
                Text(
                  l10n.preview.toUpperCase(),
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: palette.ink3,
                        fontSize: 10,
                        letterSpacing: 1.2,
                      ),
                ),
                const SizedBox(height: 7),
                _buildPreview(l10n, currency),
                const SizedBox(height: 20),
                AppTextField(
                  label: l10n.ledgerName,
                  controller: _nameCtrl,
                  prefixIcon: Icons.menu_book_outlined,
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => setState(() {}),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? l10n.nameRequired : null,
                ),
                const SizedBox(height: 13),
                AppTextField(
                  label: l10n.ledgerDesc,
                  controller: _descCtrl,
                  prefixIcon: Icons.notes_rounded,
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 13),
                AppTextField(
                  label: l10n.budgetOptional,
                  controller: _budgetCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  prefixIcon: Icons.savings_outlined,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,\s]')),
                  ],
                  onChanged: (_) => setState(() {}),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return null;
                    if (_budgetValue == null) return l10n.invalidAmount;
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                _buildColorPicker(l10n),
                const SizedBox(height: 24),
                _buildIconPicker(l10n),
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
              label: _isEditing ? l10n.saveChanges : l10n.createLedger,
              onPressed: _save,
              isLoading: _loading,
              icon: Icons.check_rounded,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPreview(AppLocalizations l10n, String currency) {
    final palette = context.palette;
    final name = _nameCtrl.text.trim();
    final description = _descCtrl.text.trim();

    return CarnetCard(
      padding: EdgeInsets.zero,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 5, color: _selectedColor),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                child: Row(
                  children: [
                    IconBadge(
                      icon: _previewIcon,
                      color: _selectedColor,
                      size: 46,
                      iconSize: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name.isEmpty ? l10n.ledgerName : name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            description.isEmpty ? l10n.coverHint : description,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: palette.ink3,
                                  fontSize: 10.5,
                                ),
                          ),
                          const SizedBox(height: 7),
                          Row(
                            children: [
                              Icon(
                                Icons.savings_outlined,
                                size: 12,
                                color: palette.ink3,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _budgetValue == null
                                    ? l10n.noBudget
                                    : '${l10n.budget} ${moneyWithCurrency(_budgetValue!, currency)}',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                      color: palette.ink3,
                                      fontSize: 10,
                                      letterSpacing: 0,
                                    ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      formatMoney(0),
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: palette.ink3,
                            fontSize: 12,
                          ),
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

  Widget _buildColorPicker(AppLocalizations l10n) {
    final palette = context.palette;
    final labels = [
      l10n.coverColorTerracotta,
      l10n.coverColorForest,
      l10n.coverColorOchre,
      l10n.coverColorBrick,
      l10n.coverColorPlum,
      l10n.coverColorSage,
      l10n.coverColorInk,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.color, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (var i = 0; i < _colors.length; i++)
              Semantics(
                selected: _selectedColor == _colors[i],
                button: true,
                label: labels[i],
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedColor = _colors[i]);
                  },
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: Center(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: _colors[i],
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _selectedColor == _colors[i]
                                ? palette.ink
                                : palette.card,
                            width: _selectedColor == _colors[i] ? 3 : 2,
                          ),
                          boxShadow: _selectedColor == _colors[i]
                              ? [
                                  BoxShadow(
                                    color: palette.ink.withValues(alpha: 0.18),
                                    blurRadius: 0,
                                    spreadRadius: 2,
                                  ),
                                ]
                              : null,
                        ),
                        child: _selectedColor == _colors[i]
                            ? Icon(
                                Icons.check_rounded,
                                color: palette.onAccent,
                                size: 18,
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildIconPicker(AppLocalizations l10n) {
    final palette = context.palette;
    final entries = ledgerIconMap.entries.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.icon, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = 7.0;
            final count = constraints.maxWidth > 550 ? 10 : 7;
            final tileWidth =
                (constraints.maxWidth - gap * (count - 1)) / count;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: entries.map((entry) {
                final selected = _selectedIcon == entry.key;
                return Semantics(
                  selected: selected,
                  button: true,
                  label: entry.key,
                  child: SizedBox(
                    width: tileWidth,
                    height: tileWidth,
                    child: Material(
                      color: selected
                          ? _selectedColor.withValues(alpha: 0.14)
                          : palette.card,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: selected ? _selectedColor : palette.rule,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _selectedIcon = entry.key);
                        },
                        child: Icon(
                          entry.value,
                          size: tileWidth * 0.45,
                          color: selected ? _selectedColor : palette.ink2,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}
