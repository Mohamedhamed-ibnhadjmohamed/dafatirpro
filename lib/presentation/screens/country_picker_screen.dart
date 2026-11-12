import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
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
  final _listCtrl = ScrollController();
  late List<CountryModel> _all;
  List<CountryModel> _filtered = [];
  String _selectedCode = '';

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController();
    _selectedCode =
        widget.initialCode ?? context.read<CountryProvider>().countryCode;
    final provider = context.read<CountryProvider>();
    _all = provider.service.getAll();
    _filtered = _all;
    _searchCtrl.addListener(_onSearch);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_listCtrl.hasClients) return;
      final index =
          _filtered.indexWhere((country) => country.code == _selectedCode);
      if (index <= 0) return;
      final target = (index * 57.0 - 80).clamp(
        0.0,
        _listCtrl.position.maxScrollExtent,
      );
      _listCtrl.jumpTo(target);
    });
  }

  @override
  void dispose() {
    _searchCtrl.removeListener(_onSearch);
    _searchCtrl.dispose();
    _listCtrl.dispose();
    super.dispose();
  }

  void _onSearch() {
    final q = _searchCtrl.text.trim();
    setState(() {
      _filtered = q.isEmpty
          ? _all
          : CountryHelper.search(
              q,
              Localizations.localeOf(context).languageCode,
            );
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final lang = Localizations.localeOf(context).languageCode;

    return Scaffold(
      backgroundColor: palette.paper,
      appBar: AppBar(
        centerTitle: true,
        title: Text(l10n.country),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
                child: TextField(
                  controller: _searchCtrl,
                  style: text.bodyMedium,
                  decoration: InputDecoration(
                    hintText: l10n.search,
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    isDense: true,
                    filled: true,
                    fillColor: palette.card,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: palette.rule),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide:
                          BorderSide(color: palette.accent, width: 1.4),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 13,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  decoration: BoxDecoration(
                    color: palette.card,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: palette.rule),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _filtered.isEmpty
                      ? Center(
                          child: Text(
                            l10n.noData,
                            style: text.bodySmall?.copyWith(
                              color: palette.ink3,
                            ),
                          ),
                        )
                      : ListView.separated(
                          controller: _listCtrl,
                          padding: EdgeInsets.zero,
                          itemCount: _filtered.length,
                          separatorBuilder: (_, _) => Divider(
                            height: 1,
                            indent: 58,
                            endIndent: 14,
                            color: palette.rule,
                          ),
                          itemBuilder: (context, index) {
                            final country = _filtered[index];
                            final selected =
                                country.code == _selectedCode;
                            final name = CountryHelper.localizedName(
                              country.code,
                              lang,
                            );
                            void selectCountry() =>
                                Navigator.pop(context, country.code);
                            return Semantics(
                              button: true,
                              selected: selected,
                              label: name,
                              onTap: selectCountry,
                              excludeSemantics: true,
                              child: Material(
                                color: selected
                                    ? palette.accentSoft
                                    : Colors.transparent,
                                child: InkWell(
                                  onTap: selectCountry,
                                  child: SizedBox(
                                    height: 56,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                      ),
                                      child: Row(
                                        children: [
                                          Text(
                                            CountryHelper.getFlagEmoji(
                                              country.code,
                                            ),
                                            style:
                                                const TextStyle(fontSize: 21),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  name,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: text.titleSmall
                                                      ?.copyWith(
                                                    fontSize: 12.5,
                                                    fontWeight:
                                                        selected
                                                            ? FontWeight.w800
                                                            : FontWeight.w600,
                                                    color: selected
                                                        ? palette.accentInk
                                                        : palette.ink,
                                                  ),
                                                ),
                                                const SizedBox(height: 1),
                                                Text(
                                                  '${country.code} · '
                                                  '+${country.phoneCode}',
                                                  style: text.labelSmall
                                                      ?.copyWith(
                                                    color: palette.ink3,
                                                    fontSize: 10,
                                                    letterSpacing: 0,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          if (selected)
                                            Icon(
                                              Icons.check_circle_rounded,
                                              size: 19,
                                              color: palette.accent,
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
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
