import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../data/models/entry.dart';
import '../../data/repositories/entry_repository.dart';
import '../widgets/dashbord_widgets.dart';

/// =====================================================
/// ➕ ADD ENTRY SCREEN
/// =====================================================
class AddEntryScreen extends StatefulWidget {
  final int ledgerId;

  const AddEntryScreen({super.key, required this.ledgerId});

  @override
  State<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends State<AddEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  bool _loading = false;
  String _type = 'income'; // income | expense

  final _repo = EntryRepository();

  @override
  void dispose() {
    _amountCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final entry = Entry(
        ledgerId: widget.ledgerId,
        type: _type,
        amount: double.parse(_amountCtrl.text.replaceAll(',', '.')),
        description: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
        date: DateTime.now().toIso8601String().substring(0, 10),
      );

      await _repo.insertEntry(entry);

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
    final isIncome = _type == 'income';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Nouvelle écriture"),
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
              /// TYPE TOGGLE
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _type = 'income'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: isIncome ? AppColors.success : Colors.transparent,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.arrow_upward_rounded,
                                color: isIncome ? Colors.white : Colors.white38,
                                size: 18,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                "Revenu",
                                style: TextStyle(
                                  color: isIncome ? Colors.white : Colors.white38,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _type = 'expense'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: !isIncome ? AppColors.danger : Colors.transparent,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.arrow_downward_rounded,
                                color: !isIncome ? Colors.white : Colors.white38,
                                size: 18,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                "Dépense",
                                style: TextStyle(
                                  color: !isIncome ? Colors.white : Colors.white38,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              /// MONTANT
              TextFormField(
                controller: _amountCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
                validator: (v) {
                  if (v == null || v.isEmpty) return "Montant requis";
                  final val = double.tryParse(v.replaceAll(',', '.'));
                  if (val == null || val <= 0) return "Montant invalide";
                  return null;
                },
                decoration: InputDecoration(
                  hintText: "0.00",
                  hintStyle: const TextStyle(color: Colors.white24, fontSize: 28),
                  suffixText: "DT",
                  suffixStyle: TextStyle(
                    color: isIncome ? AppColors.success : AppColors.danger,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: isIncome ? AppColors.success : AppColors.danger,
                    ),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.danger),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.danger),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              /// DESCRIPTION
              AppTextField(
                label: "Description (optionnel)",
                controller: _descCtrl,
                prefixIcon: Icons.notes,
              ),
              const SizedBox(height: 36),

              /// SAVE
              PrimaryButton(
                label: isIncome ? "Enregistrer le revenu" : "Enregistrer la dépense",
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
