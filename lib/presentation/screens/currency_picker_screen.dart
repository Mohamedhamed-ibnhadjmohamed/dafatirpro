import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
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
  final _listCtrl = ScrollController();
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_listCtrl.hasClients) return;
      final index =
          _filtered.indexWhere((currency) => currency.code == _selectedCode);
      if (index <= 0) return;
      final target = (index * 59.0 - 80).clamp(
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
      _filtered = q.isEmpty ? _all : CurrencyHelper.search(q);
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: palette.paper,
      appBar: AppBar(
        centerTitle: true,
        title: Text(l10n.currency),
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
                            indent: 64,
                            endIndent: 14,
                            color: palette.rule,
                          ),
                          itemBuilder: (context, index) {
                            final currency = _filtered[index];
                            final selected =
                                currency.code == _selectedCode;
                            void selectCurrency() =>
                                Navigator.pop(context, currency.code);
                            return Semantics(
                              button: true,
                              selected: selected,
                              label: currency.name == currency.code
                                  ? currency.code
                                  : '${currency.code}, ${currency.name}',
                              onTap: selectCurrency,
                              excludeSemantics: true,
                              child: Material(
                                color: selected
                                    ? palette.accentSoft
                                    : Colors.transparent,
                                child: InkWell(
                                  onTap: selectCurrency,
                                  child: SizedBox(
                                    height: 58,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 38,
                                            height: 38,
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              color: selected
                                                  ? palette.card
                                                  : palette.paperDeep,
                                              borderRadius:
                                                  BorderRadius.circular(11),
                                              border: Border.all(
                                                color: selected
                                                    ? palette.accent
                                                        .withValues(alpha: 0.3)
                                                    : palette.rule,
                                              ),
                                            ),
                                            child: Text(
                                              currency.symbol,
                                              maxLines: 1,
                                              overflow: TextOverflow.clip,
                                              style: text.labelMedium?.copyWith(
                                                color: selected
                                                    ? palette.accentInk
                                                    : palette.ink2,
                                                fontSize: 12,
                                                letterSpacing: 0,
                                              ),
                                            ),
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
                                                  currency.code,
                                                  style: text.titleSmall
                                                      ?.copyWith(
                                                    fontSize: 12.5,
                                                    fontWeight:
                                                        FontWeight.w700,
                                                  ),
                                                ),
                                                if (currency.name !=
                                                    currency.code) ...[
                                                  const SizedBox(height: 1),
                                                  Text(
                                                    currency.name,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: text.bodySmall
                                                        ?.copyWith(
                                                      color: palette.ink3,
                                                      fontSize: 10,
                                                    ),
                                                  ),
                                                ],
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
