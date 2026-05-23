import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../data/models/ledger.dart';
import '../../data/models/user.dart';
import '../../data/repositories/entry_repository.dart';
import '../../data/repositories/ledger_repository.dart';
import '../widgets/dashbord_widgets.dart';
import 'add_ledger_screen.dart';
import 'ledger_detail_screen.dart';

/// =====================================================
/// 🏠 HOME SCREEN
/// =====================================================
class HomeScreen extends StatefulWidget {
  final User? user;

  const HomeScreen({super.key, this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _ledgerRepo = LedgerRepository();
  final _entryRepo = EntryRepository();

  List<Ledger> _ledgers = [];
  Map<int, double> _balances = {};
  double _totalBalance = 0;
  double _totalIncome = 0;
  double _totalExpense = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);

    final userId = widget.user?.id ?? 1;
    final ledgers = await _ledgerRepo.getLedgersByUser(userId);

    final Map<int, double> balances = {};
    double totalInc = 0, totalExp = 0;

    for (final l in ledgers) {
      final entries = await _entryRepo.getEntriesByLedger(l.id!);
      double inc = 0, exp = 0;
      for (final e in entries) {
        if (e.type == 'income') {
          inc += e.amount;
        } else {
          exp += e.amount;
        }
      }
      balances[l.id!] = inc - exp;
      totalInc += inc;
      totalExp += exp;
    }

    setState(() {
      _ledgers = ledgers;
      _balances = balances;
      _totalIncome = totalInc;
      _totalExpense = totalExp;
      _totalBalance = totalInc - totalExp;
      _loading = false;
    });
  }

  Future<void> _deleteLedger(int id) async {
    await _ledgerRepo.deleteLedger(id);
    _load();
  }

  Color _ledgerColor(Ledger l) {
    try {
      return Color(int.parse(l.color));
    } catch (_) {
      return AppColors.primary;
    }
  }

  IconData _ledgerIcon(Ledger l) {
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
    return iconMap[l.icon] ?? Icons.book;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text("DafatirPro / دفاتر برو"),
            if (widget.user != null)
              Text(
                widget.user!.name,
                style: const TextStyle(fontSize: 12, color: Colors.white54),
              ),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
        ],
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
                    /// BALANCE CARD
                    BalanceCard(
                      totalBalance: _totalBalance,
                      totalIncome: _totalIncome,
                      totalExpense: _totalExpense,
                    ),
                    const SizedBox(height: 24),

                    /// SECTION TITLE
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Mes cahiers",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          "${_ledgers.length} cahier${_ledgers.length > 1 ? 's' : ''}",
                          style: const TextStyle(color: Colors.white54, fontSize: 13),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    /// LEDGER LIST
                    if (_ledgers.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 40),
                          child: Column(
                            children: const [
                              Icon(Icons.book_outlined, size: 60, color: Colors.white24),
                              SizedBox(height: 14),
                              Text(
                                "Aucun cahier pour l'instant",
                                style: TextStyle(color: Colors.white38),
                              ),
                              SizedBox(height: 6),
                              Text(
                                "Appuyez sur + pour créer un cahier",
                                style: TextStyle(color: Colors.white24, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ...(_ledgers.map((l) => LedgerCard(
                            title: l.name,
                            description: l.description,
                            balance: _balances[l.id!] ?? 0,
                            color: _ledgerColor(l),
                            icon: _ledgerIcon(l),
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => LedgerDetailScreen(ledger: l),
                                ),
                              );
                              _load();
                            },
                            onDelete: () => _confirmDelete(l.id!),
                          ))),

                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddLedgerScreen(userId: widget.user?.id ?? 1),
            ),
          );
          if (result == true) _load();
        },
        icon: const Icon(Icons.add),
        label: const Text("Nouveau cahier"),
      ),
    );
  }

  void _confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text("Supprimer le cahier ?", style: TextStyle(color: Colors.white)),
        content: const Text(
          "Toutes les écritures de ce cahier seront supprimées.",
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
              _deleteLedger(id);
            },
            child: const Text("Supprimer", style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }
}
