import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/country_provider.dart';
import '../../core/helpers/country_helper.dart';
import '../../data/models/country_model.dart';
import '../../l10n/app_localizations.dart';

class CountryPickerScreen extends StatefulWidget {
  final String? initialCode;
  const CountryPickerScreen({super.key, this.initialCode});

  @override
  State<CountryPickerScreen> createState() => _CountryPickerScreenState();
}

class _CountryPickerScreenState extends State<CountryPickerScreen> {
  late final TextEditingController _searchCtrl;
  late List<CountryModel> _all;
  List<CountryModel> _filtered = [];
  String _selectedCode = '';

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController();
    _selectedCode = widget.initialCode ?? context.read<CountryProvider>().countryCode;
    final provider = context.read<CountryProvider>();
    _all = provider.service.getAll();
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
      _filtered = q.isEmpty ? _all : CountryHelper.search(q, Localizations.localeOf(context).languageCode);
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.country)),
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
                      final country = _filtered[index];
                      final selected = country.code == _selectedCode;
                      return ListTile(
                        leading: Text(CountryHelper.getFlagEmoji(country.code), style: const TextStyle(fontSize: 28)),
                        title: Text(country.name),
                        subtitle: Text('${country.code} · +${country.phoneCode}'),
                        trailing: selected ? Icon(Icons.check_circle, color: cs.primary) : null,
                        onTap: () => Navigator.pop(context, country.code),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
