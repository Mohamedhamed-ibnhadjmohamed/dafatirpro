import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../core/country_provider.dart';
import '../../core/currency_provider.dart';
import '../../core/locale_provider.dart';
import '../../core/theme_provider.dart';
import '../../data/services/backup_helper.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/carnet_ui.dart';

/// Écran des paramètres : apparence, langue, région, données et informations.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    final themeProvider = context.watch<ThemeProvider>();
    final localeProvider = context.watch<LocaleProvider>();
    final currencyProvider = context.watch<CurrencyProvider>();
    final countryProvider = context.watch<CountryProvider>();
    final language = localeProvider.locale.languageCode;

    return Scaffold(
      backgroundColor: palette.paper,
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          tooltip: l10n.back,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text(l10n.settings),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              _SectionCaption(label: l10n.appearance),
              _ThemeSegmented(
                mode: themeProvider.mode,
                onChanged: themeProvider.setMode,
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Text(
                  l10n.themeHint,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: palette.ink3,
                        fontSize: 10.5,
                      ),
                ),
              ),
              const SizedBox(height: 22),
              _SectionCaption(label: l10n.language),
              CarnetGroup(
                children: [
                  for (final entry in [
                    ('fr', l10n.french),
                    ('en', l10n.english),
                    ('ar', l10n.arabic),
                  ])
                    CarnetMenuRow(
                      icon: Icons.translate_rounded,
                      iconColor: palette.ochre,
                      label: entry.$2,
                      trailing: language == entry.$1
                          ? Icon(
                              Icons.check_rounded,
                              size: 19,
                              color: palette.accent,
                            )
                          : null,
                      onTap: () =>
                          localeProvider.setLocale(Locale(entry.$1)),
                    ),
                ],
              ),
              const SizedBox(height: 22),
              _SectionCaption(label: l10n.region),
              CarnetGroup(
                children: [
                  CarnetMenuRow(
                    icon: Icons.account_balance_wallet_outlined,
                    iconColor: palette.forest,
                    label: l10n.currency,
                    value:
                        '${currencyProvider.symbol} ${currencyProvider.code}',
                    onTap: () async {
                      final result =
                          await context.push<String>('/currency-picker');
                      if (result != null) currencyProvider.setCode(result);
                    },
                  ),
                  CarnetMenuRow(
                    icon: Icons.flag_outlined,
                    iconColor: palette.accent,
                    label: l10n.country,
                    value:
                        '${countryProvider.flag} ${countryProvider.countryName}',
                    onTap: () async {
                      final result =
                          await context.push<String>('/country-picker');
                      if (result != null) {
                        countryProvider.setCountry(result);
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 22),
              _SectionCaption(label: l10n.data),
              CarnetGroup(
                children: [
                  CarnetMenuRow(
                    icon: Icons.cloud_upload_outlined,
                    iconColor: palette.accent,
                    label: l10n.backup,
                    onTap: () => BackupHelper.backup(context),
                  ),
                  CarnetMenuRow(
                    icon: Icons.cloud_download_outlined,
                    iconColor: palette.forest,
                    label: l10n.restore,
                    onTap: () => BackupHelper.restore(context),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              _SectionCaption(label: l10n.contact),
              CarnetGroup(
                children: [
                  const CarnetMenuRow(
                    icon: Icons.mail_outline_rounded,
                    label: 'Dafatir Pro',
                    value: 'contact@dafatir.pro',
                  ),
                ],
              ),
              const SizedBox(height: 22),
              _SectionCaption(label: l10n.about),
              const _AboutCard(),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionCaption extends StatelessWidget {
  final String label;

  const _SectionCaption({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(3, 14, 3, 9),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: context.palette.ink3,
              fontSize: 10,
              letterSpacing: 1.3,
            ),
      ),
    );
  }
}

/// Sélecteur segmenté clair / sombre / système.
class _ThemeSegmented extends StatelessWidget {
  final ThemeMode mode;
  final ValueChanged<ThemeMode> onChanged;

  const _ThemeSegmented({required this.mode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: palette.paperDeep,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ThemeOption(
              icon: Icons.light_mode_outlined,
              label: l10n.light,
              selected: mode == ThemeMode.light,
              onTap: () => onChanged(ThemeMode.light),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _ThemeOption(
              icon: Icons.dark_mode_outlined,
              label: l10n.dark,
              selected: mode == ThemeMode.dark,
              onTap: () => onChanged(ThemeMode.dark),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _ThemeOption(
              icon: Icons.brightness_auto_outlined,
              label: l10n.system,
              selected: mode == ThemeMode.system,
              onTap: () => onChanged(ThemeMode.system),
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeOption({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = selected ? palette.accent : palette.ink3;
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: selected ? palette.card : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: selected ? palette.rule : Colors.transparent,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 58,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 19, color: color),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: selected ? palette.ink : palette.ink3,
                        fontSize: 10,
                        letterSpacing: 0,
                        fontWeight:
                            selected ? FontWeight.w800 : FontWeight.w600,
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

/// Carte « À propos » repliable, dessinée comme une page de garde.
class _AboutCard extends StatefulWidget {
  const _AboutCard();

  @override
  State<_AboutCard> createState() => _AboutCardState();
}

class _AboutCardState extends State<_AboutCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;

    return CarnetCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 13, 12, 13),
              child: Row(
                children: [
                  const BrandMark(size: 42),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text('Dafatir', style: text.titleMedium),
                            const SizedBox(width: 5),
                            const ProBadge(),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${l10n.version} 1.0.0',
                          style: text.labelSmall?.copyWith(
                            color: palette.ink3,
                            fontSize: 10,
                            letterSpacing: 0,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: Icon(
                      Icons.expand_more_rounded,
                      color: palette.ink3,
                      size: 21,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox(width: double.infinity),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(15, 0, 15, 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Divider(color: palette.rule, height: 1),
                  const SizedBox(height: 12),
                  Text(
                    l10n.aboutDescription,
                    style: text.bodySmall?.copyWith(
                      color: palette.ink2,
                      fontSize: 11.5,
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: 11),
                  Container(
                    padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
                    decoration: BoxDecoration(
                      color: palette.forestSoft,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: palette.forest.withValues(alpha: 0.18),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.shield_outlined,
                          size: 15,
                          color: palette.forest,
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            l10n.aboutLocalFirst,
                            style: text.bodySmall?.copyWith(
                              color: palette.forest,
                              fontSize: 10,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 220),
          ),
        ],
      ),
    );
  }
}
