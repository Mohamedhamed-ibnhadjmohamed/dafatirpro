import 'package:flutter/material.dart';
import '../../core/helpers/country_helper.dart';
import '../../data/models/currency_model.dart';
import '../../l10n/app_localizations.dart';

class CurrencyPickerScreen extends StatefulWidget {
  final String? initialCode;
  const CurrencyPickerScreen({super.key, this.initialCode});

  @override
  State<CurrencyPickerScreen> createState() => _CurrencyPickerScreenState();
}

class _CurrencyPickerScreenState extends State<CurrencyPickerScreen> {
  late final TextEditingController _searchCtrl;
  List<CurrencyModel> _all = [];
  List<CurrencyModel> _filtered = [];
  String _selectedCode = '';

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController();
    _selectedCode = widget.initialCode ?? 'TND';
    _all = CurrencyHelper.all;
    _filtered = _all;
    _searchCtrl.addListener(_onSearch);
  }

  @override
  void dispose() {
    _searchCtrl.removeListener(_onSearch);
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearch() {
    final q = _searchCtrl.text.trim();
    setState(() {
      _filtered = q.isEmpty ? _all : CurrencyHelper.search(q);
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.currency)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: l10n.search,
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: _filtered.isEmpty
                ? Center(child: Text(l10n.noData, style: TextStyle(color: cs.onSurface.withValues(alpha: 0.38))))
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: _filtered.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final currency = _filtered[index];
                      final selected = currency.code == _selectedCode;
                      return ListTile(
                        leading: Container(
                          width: 44,
                          height: 44,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: cs.primaryContainer.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(currency.symbol, style: TextStyle(fontSize: 20, color: cs.primary)),
                        ),
                        title: Text(currency.code),
                        subtitle: Text(currency.symbol),
                        trailing: selected ? Icon(Icons.check_circle, color: cs.primary) : null,
                        onTap: () => Navigator.pop(context, currency.code),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
