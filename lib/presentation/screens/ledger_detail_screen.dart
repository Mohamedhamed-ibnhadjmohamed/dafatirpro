import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../data/models/entry.dart';
import '../../data/models/ledger.dart';
import '../../data/repositories/entry_repository.dart';
import '../widgets/dashbord_widgets.dart';
import 'add_entry_screen.dart';

/// =====================================================
/// 📒 LEDGER DETAIL SCREEN
/// =====================================================
class LedgerDetailScreen extends StatefulWidget {
  final Ledger ledger;

  const LedgerDetailScreen({super.key, required this.ledger});

  @override
  State<LedgerDetailScreen> createState() => _LedgerDetailScreenState();
}

class _LedgerDetailScreenState extends State<LedgerDetailScreen> {
  final _repo = EntryRepository();
  List<Entry> _entries = [];
  double _balance = 0;
  double _income = 0;
  double _expense = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final entries = await _repo.getEntriesByLedger(widget.ledger.id!);

    double inc = 0, exp = 0;
    for (final e in entries) {
      if (e.type == 'income') {
        inc += e.amount;
      } else {
        exp += e.amount;
      }
    }

    setState(() {
      _entries = entries;
      _income = inc;
      _expense = exp;
      _balance = inc - exp;
      _loading = false;
    });
  }

  Future<void> _deleteEntry(int id) async {
    await _repo.deleteEntry(id);
    _load();
  }

  Color get _ledgerColor {
    try {
      return Color(int.parse(widget.ledger.color));
    } catch (_) {
      return AppColors.primary;
    }
  }

  IconData get _ledgerIcon {
    const iconMap = {
      'wallet': Icons.account_balance_wallet,
      'shopping': Icons.shopping_cart,
      'home': Icons.home,
      'car': Icons.directions_car,
      'food': Icons.restaurant,
      'travel': Icons.flight,
      'school': Icons.school,
      'health': Icons.medical_services,
      'games': Icons.sports_esports,
      'work': Icons.work,
    };
    return iconMap[widget.ledger.icon] ?? Icons.book;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.ledger.name),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddEntryScreen(ledgerId: widget.ledger.id!),
            ),
          );
          if (result == true) _load();
        },
        icon: const Icon(Icons.add),
        label: const Text("Écriture"),
        backgroundColor: AppColors.secondary,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.secondary))
          : RefreshIndicator(
              onRefresh: _load,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// HEADER CARD
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            _ledgerColor,
                            _ledgerColor.withOpacity(0.6),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(_ledgerIcon, color: Colors.white, size: 26),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.ledger.name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (widget.ledger.description != null &&
                                      widget.ledger.description!.isNotEmpty)
                                    Text(
                                      widget.ledger.description!,
                                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                                    ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            "${_balance >= 0 ? '+' : ''}${_balance.toStringAsFixed(2)} DT",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _MiniStat(
                                label: "Revenus",
                                value: _income,
                                color: AppColors.success,
                                icon: Icons.arrow_upward_rounded,
                              ),
                              _MiniStat(
                                label: "Dépenses",
                                value: _expense,
                                color: AppColors.danger,
                                icon: Icons.arrow_downward_rounded,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    /// ENTRIES LIST
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Écritures",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          "${_entries.length} opération${_entries.length > 1 ? 's' : ''}",
                          style: const TextStyle(color: Colors.white54, fontSize: 13),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    if (_entries.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 40),
                          child: Column(
                            children: [
                              const Icon(Icons.inbox_outlined, size: 56, color: Colors.white24),
                              const SizedBox(height: 12),
                              const Text(
                                "Aucune écriture pour l'instant",
                                style: TextStyle(color: Colors.white38),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                "Appuyez sur + pour ajouter une écriture",
                                style: TextStyle(color: Colors.white24, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ...(_entries.map((e) => EntryCard(
                            type: e.type,
                            amount: e.amount,
                            description: e.description,
                            date: e.date,
                            onDelete: () => _confirmDelete(e.id!),
                          ))),

                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
    );
  }

  void _confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text("Supprimer ?", style: TextStyle(color: Colors.white)),
        content: const Text(
          "Cette écriture sera supprimée définitivement.",
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annuler", style: TextStyle(color: Colors.white54)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteEntry(id);
            },
            child: const Text("Supprimer", style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  final IconData icon;

  const _MiniStat({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
            Text(
              "${value.toStringAsFixed(2)} DT",
              style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ],
    );
  }
}
