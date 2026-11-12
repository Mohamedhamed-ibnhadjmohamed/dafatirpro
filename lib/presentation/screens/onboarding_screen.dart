import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../core/country_provider.dart';
import '../../core/data/countries.dart';
import '../../core/helpers/country_helper.dart';
import '../../core/locale_provider.dart';
import '../../core/session_provider.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/carnet_ui.dart';
import '../widgets/dashboard_widgets.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;
  String _selectedCountryCode = 'TN';
  String _selectedLangCode = 'fr';

  static const int _totalPages = 5;

  void _skip() {
    _done();
  }

  void _next() {
    _controller.nextPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _done() async {
    final session = context.read<SessionProvider>();
    final localeProvider = context.read<LocaleProvider>();
    final countryProvider = context.read<CountryProvider>();
    await localeProvider.setLocale(Locale(_selectedLangCode));
    await countryProvider.setCountry(_selectedCountryCode);
    await session.setOnboardingDone();
    if (mounted) context.go('/login');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: palette.paper,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 12, 0),
                  child: Row(
                    children: [
                      const BrandMark(size: 32),
                      const SizedBox(width: 9),
                      Text(
                        'Dafatir',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontSize: 16,
                            ),
                      ),
                      const SizedBox(width: 5),
                      const ProBadge(),
                      const Spacer(),
                      TextButton(
                        onPressed: _skip,
                        style: TextButton.styleFrom(
                          foregroundColor: palette.ink3,
                          minimumSize: const Size(0, 44),
                        ),
                        child: Text(l10n.skip),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView(
                    controller: _controller,
                    onPageChanged: (i) => setState(() => _page = i),
                    children: _buildPages(l10n, palette),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 6, 24, 12),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          _totalPages,
                          (i) => _Dot(active: i == _page),
                        ),
                      ),
                      const SizedBox(height: 18),
                      PrimaryButton(
                        label: _page < _totalPages - 1
                            ? l10n.next
                            : l10n.start,
                        onPressed:
                            _page < _totalPages - 1 ? _next : _done,
                        icon: _page < _totalPages - 1
                            ? Icons.arrow_forward_rounded
                            : Icons.check_rounded,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildPages(AppLocalizations l10n, AppPalette palette) {
    return [
      _FeaturePage(
        data: _OnboardingData(
          icon: Icons.account_balance_wallet_outlined,
          title: l10n.onboardingTitle1,
          desc: l10n.onboardingDesc1,
        ),
        color: palette.forest,
      ),
      _FeaturePage(
        data: _OnboardingData(
          icon: Icons.insights_outlined,
          title: l10n.onboardingTitle2,
          desc: l10n.onboardingDesc2,
        ),
        color: palette.ochre,
      ),
      _FeaturePage(
        data: _OnboardingData(
          icon: Icons.shield_outlined,
          title: l10n.onboardingTitle3,
          desc: l10n.onboardingDesc3,
        ),
        color: palette.accent,
      ),
      _LanguagePage(
        selectedLangCode: _selectedLangCode,
        onChanged: (code) {
          context.read<LocaleProvider>().setLocale(Locale(code));
          setState(() => _selectedLangCode = code);
        },
      ),
      _CountryPage(
        selectedCode: _selectedCountryCode,
        langCode: _selectedLangCode,
        onChanged: (code) => setState(() => _selectedCountryCode = code),
      ),
    ];
  }
}

class _Dot extends StatelessWidget {
  final bool active;

  const _Dot({required this.active});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      margin: const EdgeInsets.symmetric(horizontal: 3.5),
      height: 6,
      width: active ? 22 : 6,
      decoration: BoxDecoration(
        color: active ? palette.accent : palette.rule,
        borderRadius: BorderRadius.circular(99),
      ),
    );
  }
}

class _OnboardingData {
  final IconData icon;
  final String title;
  final String desc;

  const _OnboardingData({
    required this.icon,
    required this.title,
    required this.desc,
  });
}

/// Page d'introduction avec une illustration de page de carnet.
class _FeaturePage extends StatelessWidget {
  final _OnboardingData data;
  final Color color;

  const _FeaturePage({required this.data, required this.color});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = Theme.of(context).textTheme;

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(26, 14, 26, 20),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight - 34),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _NotebookIllustration(icon: data.icon, color: color),
              const SizedBox(height: 30),
              Text(
                data.title,
                textAlign: TextAlign.center,
                style: text.displaySmall?.copyWith(
                  fontSize: 30,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Text(
                  data.desc,
                  textAlign: TextAlign.center,
                  style: text.bodyLarge?.copyWith(
                    color: palette.ink2,
                    fontSize: 13,
                    height: 1.6,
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

/// Faux feuillet ligné, avec l'icône de la fonction au centre.
class _NotebookIllustration extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _NotebookIllustration({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: AspectRatio(
        aspectRatio: 1.55,
        child: Container(
          decoration: BoxDecoration(
            color: palette.card,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: palette.rule),
          ),
          clipBehavior: Clip.antiAlias,
          child: CustomPaint(
            painter: _PageLinesPainter(
              lineColor: palette.rule.withValues(alpha: 0.7),
              marginColor: color.withValues(alpha: 0.35),
              marginOnRight: isRtl,
            ),
            child: Stack(
              children: [
                Positioned(
                  top: 16,
                  left: isRtl ? null : 20,
                  right: isRtl ? 20 : null,
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                Center(
                  child: Container(
                    width: 82,
                    height: 82,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(
                        color: color.withValues(alpha: 0.22),
                      ),
                    ),
                    child: Icon(icon, size: 38, color: color),
                  ),
                ),
                Positioned(
                  bottom: 18,
                  left: 20,
                  right: 20,
                  child: Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: Container(
                          height: 7,
                          decoration: BoxDecoration(
                            color: palette.paperDeep,
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 3,
                        child: Container(
                          height: 7,
                          decoration: BoxDecoration(
                            color: palette.paperDeep,
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PageLinesPainter extends CustomPainter {
  final Color lineColor;
  final Color marginColor;
  final bool marginOnRight;

  const _PageLinesPainter({
    required this.lineColor,
    required this.marginColor,
    required this.marginOnRight,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = lineColor
      ..strokeWidth = 1;
    for (var y = 52.0; y < size.height - 26; y += 24) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
    final margin = Paint()
      ..color = marginColor
      ..strokeWidth = 1.5;
    final x = marginOnRight ? size.width - 28 : 28.0;
    canvas.drawLine(Offset(x, 0), Offset(x, size.height), margin);
  }

  @override
  bool shouldRepaint(covariant _PageLinesPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor ||
      oldDelegate.marginColor != marginColor ||
      oldDelegate.marginOnRight != marginOnRight;
}

/// Choix de la langue, présenté comme un sommaire de carnet.
class _LanguagePage extends StatelessWidget {
  final String selectedLangCode;
  final ValueChanged<String> onChanged;

  const _LanguagePage({
    required this.selectedLangCode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final langs = [
      ('fr', l10n.french, '🇫🇷'),
      ('en', l10n.english, '🇬🇧'),
      ('ar', l10n.arabic, '🇸🇦'),
    ];

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(26, 16, 26, 20),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight - 36),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconBadge(
                icon: Icons.translate_rounded,
                color: palette.ochre,
                size: 54,
                iconSize: 26,
              ),
              const SizedBox(height: 18),
              Text(
                l10n.chooseLanguage,
                textAlign: TextAlign.center,
                style: text.displaySmall?.copyWith(
                  fontSize: 27,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 22),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  children: langs
                      .map(
                        (lang) => Padding(
                          padding: const EdgeInsets.only(bottom: 9),
                          child: _SelectTile(
                            leading: Text(
                              lang.$3,
                              style: const TextStyle(fontSize: 23),
                            ),
                            label: lang.$2,
                            selected: lang.$1 == selectedLangCode,
                            onTap: () => onChanged(lang.$1),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectTile extends StatelessWidget {
  final Widget leading;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SelectTile({
    required this.leading,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: selected ? palette.accentSoft : palette.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? palette.accent : palette.rule,
            width: selected ? 1.4 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 60,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Row(
                children: [
                  leading,
                  const SizedBox(width: 13),
                  Expanded(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: selected
                                ? palette.accentInk
                                : palette.ink,
                            fontSize: 13.5,
                            fontWeight: selected
                                ? FontWeight.w800
                                : FontWeight.w600,
                          ),
                    ),
                  ),
                  if (selected)
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: palette.accent,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check_rounded,
                        size: 14,
                        color: palette.onAccent,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Choix du pays avec recherche locale.
class _CountryPage extends StatefulWidget {
  final String selectedCode;
  final String langCode;
  final ValueChanged<String> onChanged;

  const _CountryPage({
    required this.selectedCode,
    required this.langCode,
    required this.onChanged,
  });

  @override
  State<_CountryPage> createState() => _CountryPageState();
}

class _CountryPageState extends State<_CountryPage> {
  final _searchCtrl = TextEditingController();
  final _listCtrl = ScrollController();
  List<CountryEntry> _all = [];
  List<CountryEntry> _filtered = [];

  @override
  void initState() {
    super.initState();
    _all = CountryData.all;
    _filtered = _all;
    _searchCtrl.addListener(_onSearch);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_listCtrl.hasClients) return;
      final index =
          _filtered.indexWhere((country) => country.code == widget.selectedCode);
      if (index <= 0) return;
      final target = (index * 55.0 - 110).clamp(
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
    final q = _searchCtrl.text.trim().toLowerCase();
    setState(() {
      _filtered = q.isEmpty
          ? _all
          : _all.where((c) {
              final name = CountryHelper.localizedName(c.code, widget.langCode)
                  .toLowerCase();
              return name.contains(q) || c.code.toLowerCase().contains(q);
            }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
      child: Column(
        children: [
          Row(
            children: [
              IconBadge(
                icon: Icons.public_rounded,
                color: palette.forest,
                size: 42,
                iconSize: 21,
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  l10n.chooseCountry,
                  style: text.headlineSmall?.copyWith(fontSize: 23),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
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
                borderSide: BorderSide(color: palette.accent, width: 1.4),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Container(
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
                        indent: 54,
                        endIndent: 14,
                        color: palette.rule,
                      ),
                      itemBuilder: (context, index) {
                        final entry = _filtered[index];
                        final selected = entry.code == widget.selectedCode;
                        final name = CountryHelper.localizedName(
                          entry.code,
                          widget.langCode,
                        );
                        return InkWell(
                          onTap: () => widget.onChanged(entry.code),
                          child: SizedBox(
                            height: 54,
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 14),
                              child: Row(
                                children: [
                                  Text(
                                    CountryHelper.getFlagEmoji(entry.code),
                                    style: const TextStyle(fontSize: 21),
                                  ),
                                  const SizedBox(width: 11),
                                  Expanded(
                                    child: Text(
                                      name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: text.titleSmall?.copyWith(
                                        fontSize: 12.5,
                                        fontWeight: selected
                                            ? FontWeight.w800
                                            : FontWeight.w500,
                                        color: selected
                                            ? palette.accentInk
                                            : palette.ink,
                                      ),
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
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
