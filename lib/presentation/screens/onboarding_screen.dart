import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/country_provider.dart';
import '../../core/locale_provider.dart';
import '../../core/session_provider.dart';
import '../../core/data/countries.dart';
import '../../core/helpers/country_helper.dart';
import '../../l10n/app_localizations.dart';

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
    _controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
  }

  void _done() async {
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
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: _skip,
                child: Text(l10n.skip, style: TextStyle(color: cs.primary)),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (i) => setState(() => _page = i),
                children: _buildPages(l10n, cs),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_totalPages, (i) => _dot(i == _page, cs)),
            ),
            const SizedBox(height: 32),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cs.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: _page < _totalPages - 1 ? _next : _done,
                  child: Text(
                    _page < _totalPages - 1 ? l10n.next : l10n.start,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildPages(AppLocalizations l10n, ColorScheme cs) {
    return [
      _OnboardingPage(
        data: _OnboardingData(
          icon: Icons.account_balance_wallet_rounded,
          title: l10n.onboardingTitle1,
          desc: l10n.onboardingDesc1,
        ),
        cs: cs,
      ),
      _OnboardingPage(
        data: _OnboardingData(
          icon: Icons.bar_chart_rounded,
          title: l10n.onboardingTitle2,
          desc: l10n.onboardingDesc2,
        ),
        cs: cs,
      ),
      _OnboardingPage(
        data: _OnboardingData(
          icon: Icons.security_rounded,
          title: l10n.onboardingTitle3,
          desc: l10n.onboardingDesc3,
        ),
        cs: cs,
      ),
      _OnboardingLangPage(
        cs: cs,
        selectedLangCode: _selectedLangCode,
        onChanged: (code) {
          context.read<LocaleProvider>().setLocale(Locale(code));
          setState(() => _selectedLangCode = code);
        },
      ),
      _OnboardingCountryPage(
        cs: cs,
        selectedCode: _selectedCountryCode,
        langCode: _selectedLangCode,
        onChanged: (code) => setState(() => _selectedCountryCode = code),
      ),
    ];
  }

  Widget _dot(bool active, ColorScheme cs) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      height: 8,
      width: active ? 24 : 8,
      decoration: BoxDecoration(
        color: active ? cs.primary : cs.onSurface.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

class _OnboardingData {
  final IconData icon;
  final String title;
  final String desc;
  const _OnboardingData({required this.icon, required this.title, required this.desc});
}

class _OnboardingPage extends StatelessWidget {
  final _OnboardingData data;
  final ColorScheme cs;
  const _OnboardingPage({required this.data, required this.cs});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: 120,
            width: 120,
            decoration: BoxDecoration(
              color: cs.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Icon(data.icon, size: 60, color: cs.primary),
          ),
          const SizedBox(height: 32),
          Text(data.title, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: cs.onSurface),
               textAlign: TextAlign.center),
          const SizedBox(height: 12),
          Text(data.desc, style: TextStyle(fontSize: 15, color: cs.onSurface.withValues(alpha: 0.6)),
               textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _OnboardingLangPage extends StatelessWidget {
  final ColorScheme cs;
  final String selectedLangCode;
  final ValueChanged<String> onChanged;

  const _OnboardingLangPage({
    required this.cs,
    required this.selectedLangCode,
    required this.onChanged,
  });

  static const _langs = [
    _LangData('fr', 'Français', '🇫🇷'),
    _LangData('en', 'English', '🇬🇧'),
    _LangData('ar', 'العربية', '🇸🇦'),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.language_rounded, size: 60, color: cs.primary),
          const SizedBox(height: 24),
          Text(l10n.chooseLanguage, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
               textAlign: TextAlign.center),
          const SizedBox(height: 24),
          ..._langs.map((lang) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _LangTile(
              cs: cs,
              lang: lang,
              selected: lang.code == selectedLangCode,
              onTap: () => onChanged(lang.code),
            ),
          )),
        ],
      ),
    );
  }
}

class _LangData {
  final String code;
  final String name;
  final String flag;
  const _LangData(this.code, this.name, this.flag);
}

class _LangTile extends StatelessWidget {
  final ColorScheme cs;
  final _LangData lang;
  final bool selected;
  final VoidCallback onTap;

  const _LangTile({
    required this.cs,
    required this.lang,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: selected ? cs.primary.withValues(alpha: 0.1) : cs.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? cs.primary : cs.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Text(lang.flag, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                lang.name,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  color: selected ? cs.primary : cs.onSurface,
                ),
              ),
            ),
            if (selected)
              Icon(Icons.check_circle, color: cs.primary, size: 24),
          ],
        ),
      ),
    );
  }
}

class _OnboardingCountryPage extends StatefulWidget {
  final ColorScheme cs;
  final String selectedCode;
  final String langCode;
  final ValueChanged<String> onChanged;

  const _OnboardingCountryPage({
    required this.cs,
    required this.selectedCode,
    required this.langCode,
    required this.onChanged,
  });

  @override
  State<_OnboardingCountryPage> createState() => _OnboardingCountryPageState();
}

class _OnboardingCountryPageState extends State<_OnboardingCountryPage> {
  final _searchCtrl = TextEditingController();
  List<CountryEntry> _all = [];
  List<CountryEntry> _filtered = [];

  @override
  void initState() {
    super.initState();
    _all = CountryData.all;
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
    final q = _searchCtrl.text.trim().toLowerCase();
    setState(() {
      _filtered = q.isEmpty
          ? _all
          : _all.where((c) {
              final name = CountryHelper.localizedName(c.code, widget.langCode).toLowerCase();
              return name.contains(q) || c.code.toLowerCase().contains(q);
            }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Icon(Icons.flag_rounded, size: 60, color: widget.cs.primary),
          const SizedBox(height: 16),
          Text(l10n.chooseCountry, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
               textAlign: TextAlign.center),
          const SizedBox(height: 16),
          TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(
              hintText: l10n.search,
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              filled: true,
              fillColor: widget.cs.surface,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _filtered.isEmpty
                ? Center(child: Text(l10n.noData, style: TextStyle(color: widget.cs.onSurface.withValues(alpha: 0.38))))
                : ListView.separated(
                    itemCount: _filtered.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final entry = _filtered[index];
                      final selected = entry.code == widget.selectedCode;
                      final name = CountryHelper.localizedName(entry.code, widget.langCode);
                      return ListTile(
                        leading: Text(CountryHelper.getFlagEmoji(entry.code), style: const TextStyle(fontSize: 28)),
                        title: Text(name),
                        trailing: selected ? Icon(Icons.check_circle, color: widget.cs.primary) : null,
                        onTap: () => widget.onChanged(entry.code),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
