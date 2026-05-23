import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../data/models/ledger.dart';
import '../../data/repositories/ledger_repository.dart';
import '../widgets/dashbord_widgets.dart';

/// =====================================================
/// ➕ ADD LEDGER SCREEN
/// =====================================================
class AddLedgerScreen extends StatefulWidget {
  final int userId;

  const AddLedgerScreen({super.key, required this.userId});

  @override
  State<AddLedgerScreen> createState() => _AddLedgerScreenState();
}

class _AddLedgerScreenState extends State<AddLedgerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  bool _loading = false;

  final _repo = LedgerRepository();

  /// Couleurs disponibles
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

  /// Icônes disponibles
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
  ];

  Color _selectedColor = AppColors.primary;
  String _selectedIcon = 'wallet';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final ledger = Ledger(
        userId: widget.userId,
        name: _nameCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        color: _selectedColor.value.toString(),
        icon: _selectedIcon,
        createdAt: DateTime.now().toIso8601String(),
      );

      await _repo.insertLedger(ledger);

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur: $e"), backgroundColor: AppColors.danger),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Nouveau cahier"),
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
              /// PREVIEW
              Center(
                child: Container(
                  height: 80,
                  width: 80,
                  decoration: BoxDecoration(
                    color: _selectedColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _selectedColor),
                  ),
                  child: Icon(
                    _icons.firstWhere((e) => e['key'] == _selectedIcon)['icon'],
                    color: _selectedColor,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              /// NOM
              AppTextField(
                label: "Nom du cahier",
                controller: _nameCtrl,
                prefixIcon: Icons.book_outlined,
                validator: (v) => v == null || v.isEmpty ? "Nom requis" : null,
              ),
              const SizedBox(height: 14),

              /// DESCRIPTION
              AppTextField(
                label: "Description (optionnel)",
                controller: _descCtrl,
                prefixIcon: Icons.notes,
              ),
              const SizedBox(height: 24),

              /// COULEUR
              const Text(
                "Couleur",
                style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600),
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
                            ? Border.all(color: Colors.white, width: 3)
                            : null,
                      ),
                      child: selected
                          ? const Icon(Icons.check, color: Colors.white, size: 18)
                          : null,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              /// ICONE
              const Text(
                "Icône",
                style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600),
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
                            ? _selectedColor.withOpacity(0.3)
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: selected
                            ? Border.all(color: _selectedColor, width: 2)
                            : null,
                      ),
                      child: Icon(
                        item['icon'],
                        color: selected ? _selectedColor : Colors.white54,
                        size: 24,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 36),

              /// SAVE BUTTON
              PrimaryButton(
                label: "Créer le cahier",
                onPressed: _save,
                isLoading: _loading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
