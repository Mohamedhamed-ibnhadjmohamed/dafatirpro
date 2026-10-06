import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../core/feedback_helper.dart';
import '../../core/ledger_helpers.dart';
import '../../core/session_provider.dart';
import '../../data/models/ledger.dart';
import '../../data/repositories/ledger_repository.dart';
import '../../l10n/app_localizations.dart';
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
  final _nameCtrl = TextEditingController(); // Contrôle du nom
  final _descCtrl = TextEditingController(); // Contrôle de la description
  final _budgetCtrl = TextEditingController(); // Contrôle du budget
  bool _loading = false;
  final _repo = LedgerRepository();

  // Palette de couleurs disponibles pour le cahier
  final List<Color> _colors = [
    AppColors.primary,
    AppColors.secondary,
    AppColors.success,
    AppColors.warning,
    AppColors.danger,
    Colors.purple,
    Colors.orange,
    Colors.teal,
  ];

  // Liste des icônes disponibles pour le cahier
  final List<Map<String, dynamic>> _icons = [
    {'icon': Icons.account_balance_wallet, 'key': 'wallet'},
    {'icon': Icons.shopping_cart, 'key': 'shopping'},
    {'icon': Icons.home, 'key': 'home'},
    {'icon': Icons.directions_car, 'key': 'car'},
    {'icon': Icons.restaurant, 'key': 'food'},
    {'icon': Icons.flight, 'key': 'travel'},
    {'icon': Icons.school, 'key': 'school'},
    {'icon': Icons.medical_services, 'key': 'health'},
    {'icon': Icons.sports_esports, 'key': 'games'},
    {'icon': Icons.work, 'key': 'work'},
    {'icon': Icons.fitness_center, 'key': 'fitness'},
    {'icon': Icons.pets, 'key': 'pets'},
    {'icon': Icons.music_note, 'key': 'music'},
    {'icon': Icons.shopping_bag, 'key': 'bag'},
    {'icon': Icons.brush, 'key': 'art'},
    {'icon': Icons.forest, 'key': 'nature'},
    {'icon': Icons.coffee, 'key': 'coffee'},
    {'icon': Icons.water_drop, 'key': 'water'},
    {'icon': Icons.electric_bolt, 'key': 'energy'},
    {'icon': Icons.phone_android, 'key': 'mobile'},
    {'icon': Icons.laptop, 'key': 'tech'},
    {'icon': Icons.book, 'key': 'book'},
    {'icon': Icons.child_care, 'key': 'child'},
    {'icon': Icons.card_giftcard, 'key': 'gift'},
    {'icon': Icons.local_grocery_store, 'key': 'groceries'},
    {'icon': Icons.checkroom, 'key': 'clothing'},
    {'icon': Icons.build, 'key': 'repair'},
    {'icon': Icons.pending_actions, 'key': 'bills'},
    {'icon': Icons.savings, 'key': 'savings'},
    {'icon': Icons.download, 'key': 'salary'},
    {'icon': Icons.movie, 'key': 'entertainment'},
    {'icon': Icons.church, 'key': 'religious'},
    {'icon': Icons.train, 'key': 'transport'},
    {'icon': Icons.agriculture, 'key': 'agriculture'},
    {'icon': Icons.real_estate_agent, 'key': 'realestate'},
    {'icon': Icons.payments, 'key': 'payments'},
    {'icon': Icons.rocket_launch, 'key': 'investment'},
    {'icon': Icons.diversity_3, 'key': 'family'},
    {'icon': Icons.celebration, 'key': 'celebration'},
    {'icon': Icons.account_balance, 'key': 'bank'},
  ];

  Color _selectedColor = AppColors.primary;
  String _selectedIcon = 'wallet';

  /// Retourne vrai si on modifie un cahier existant.
  bool get _isEditing => widget.ledger != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      // Pré-remplir les champs avec les données du cahier existant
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

  /// Sauvegarde le cahier (création ou mise à jour) en base de données.
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _loading = true);
    try {
      if (_isEditing) {
        // Mise à jour d'un cahier existant
        final l = widget.ledger!;
        final updated = l.copyWith(
          name: _nameCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          budget: double.tryParse(_budgetCtrl.text.replaceAll(',', '.'))?.abs(),
          color: _selectedColor.toARGB32().toString(),
          icon: _selectedIcon,
          updatedAt: DateTime.now(),
        );
        await _repo.updateLedger(updated);
        if (!mounted) return;
        showSuccess(context, l10n.ledgerUpdated);
      } else {
        // Création d'un nouveau cahier
        final userId = context.read<SessionProvider>().currentUserId ?? 1;
        final ledger = Ledger(
          userId: userId,
          name: _nameCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          color: _selectedColor.toARGB32().toString(),
          icon: _selectedIcon,
          createdAt: DateTime.now(),
          budget: double.tryParse(_budgetCtrl.text.replaceAll(',', '.'))?.abs(),
        );
        await _repo.insertLedger(ledger);
        if (!mounted) return;
        showSuccess(context, l10n.ledgerCreated);
      }
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      showError(context, l10n.genericError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(_isEditing ? l10n.editLedger : l10n.newLedger),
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
              Center(
                child: Container(
                  height: 80,
                  width: 80,
                  decoration: BoxDecoration(
                    color: _selectedColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _selectedColor),
                  ),
                  child: Icon(
                    _icons
                        .firstWhere(
                          (e) => e['key'] == _selectedIcon,
                          orElse: () => const {'key': 'book', 'icon': Icons.book_outlined},
                        )['icon'],
                    color: _selectedColor,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              AppTextField(
                label: l10n.ledgerName,
                controller: _nameCtrl,
                prefixIcon: Icons.book_outlined,
                validator: (v) =>
                    v == null || v.isEmpty ? l10n.nameRequired : null,
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: l10n.ledgerDesc,
                controller: _descCtrl,
                prefixIcon: Icons.notes,
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: l10n.budgetOptional,
                controller: _budgetCtrl,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                prefixIcon: Icons.monetization_on_outlined,
              ),
              const SizedBox(height: 24),
              _buildColorPicker(),
              const SizedBox(height: 24),
              _buildIconPicker(),
              const SizedBox(height: 36),
              PrimaryButton(
                label: _isEditing ? l10n.saveChanges : l10n.createLedger,
                onPressed: _save,
                isLoading: _loading,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildColorPicker() {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.color,
          style: TextStyle(
            color: cs.onSurface.withValues(alpha: 0.7),
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: _colors.map((c) {
            final selected = _selectedColor == c;
            return GestureDetector(
              onTap: () => setState(() => _selectedColor = c),
              child: Container(
                height: 36,
                width: 36,
                decoration: BoxDecoration(
                  color: c,
                  shape: BoxShape.circle,
                  border: selected
                      ? Border.all(color: cs.onSurface, width: 3)
                      : null,
                ),
                child: selected
                    ? Icon(Icons.check, color: cs.onSurface, size: 18)
                    : null,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildIconPicker() {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.icon,
          style: TextStyle(
            color: cs.onSurface.withValues(alpha: 0.7),
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: _icons.map((item) {
            final selected = _selectedIcon == item['key'];
            return GestureDetector(
              onTap: () => setState(() => _selectedIcon = item['key']),
              child: Container(
                height: 50,
                width: 50,
                decoration: BoxDecoration(
                  color: selected
                      ? _selectedColor.withValues(alpha: 0.3)
                      : cs.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: selected
                      ? Border.all(color: _selectedColor, width: 2)
                      : null,
                ),
                child: Icon(
                  item['icon'],
                  color: selected
                      ? _selectedColor
                      : cs.onSurface.withValues(alpha: 0.54),
                  size: 24,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
