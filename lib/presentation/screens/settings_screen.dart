import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme_provider.dart';
import '../../core/locale_provider.dart';
import '../../core/currency_provider.dart';
import '../../core/country_provider.dart';
import '../../data/services/backup_helper.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/section_header.dart';
import '../widgets/menu_tile.dart';

/// Écran des paramètres permettant de configurer le thème, la langue, la devise, et d'accéder
/// aux sections de sauvegarde, de contact et d'information sur l'application.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final localeProvider = context.watch<LocaleProvider>();
    final currencyProvider = context.watch<CurrencyProvider>();
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(l10n.settings),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Section Apparence — choix du thème
          SectionHeader(label: l10n.appearance, color: cs.onSurface),
          const SizedBox(height: 8),
          _ThemeOption(
            icon: Icons.dark_mode, label: l10n.dark,
            value: ThemeMode.dark, groupValue: themeProvider.mode,
            onChanged: (v) => themeProvider.setMode(ThemeMode.dark), cs: cs,
          ),
          _ThemeOption(
            icon: Icons.light_mode, label: l10n.light,
            value: ThemeMode.light, groupValue: themeProvider.mode,
            onChanged: (v) => themeProvider.setMode(ThemeMode.light), cs: cs,
          ),
          _ThemeOption(
            icon: Icons.brightness_auto, label: l10n.system,
            value: ThemeMode.system, groupValue: themeProvider.mode,
            onChanged: (v) => themeProvider.setMode(ThemeMode.system), cs: cs,
          ),
          const SizedBox(height: 28),
          // Section Langue — choix entre Français, Anglais et Arabe
          SectionHeader(label: l10n.language, color: cs.onSurface),
          const SizedBox(height: 8),
          _LangOption(
            icon: Icons.language, label: l10n.french, code: 'fr',
            groupValue: localeProvider.locale.languageCode, cs: cs,
            onChanged: () => localeProvider.setLocale(const Locale('fr')),
          ),
          _LangOption(
            icon: Icons.language, label: l10n.english, code: 'en',
            groupValue: localeProvider.locale.languageCode, cs: cs,
            onChanged: () => localeProvider.setLocale(const Locale('en')),
          ),
          _LangOption(
            icon: Icons.language, label: l10n.arabic, code: 'ar',
            groupValue: localeProvider.locale.languageCode, cs: cs,
            onChanged: () => localeProvider.setLocale(const Locale('ar')),
          ),
          const SizedBox(height: 28),
          // Section Devise
          SectionHeader(label: l10n.currency, color: cs.onSurface),
          const SizedBox(height: 8),
          MenuTile(
            icon: Icons.monetization_on_outlined,
            label: '${currencyProvider.symbol} ${currencyProvider.code}',
            cs: cs,
            trailing: const Icon(Icons.chevron_right, size: 20),
            onTap: () async {
              final result = await context.push<String>('/currency-picker');
              if (result != null) currencyProvider.setCode(result);
            },
          ),
          const SizedBox(height: 28),
          // Section Pays
          SectionHeader(label: l10n.country, color: cs.onSurface),
          const SizedBox(height: 8),
          MenuTile(
            icon: Icons.flag_outlined,
            label: '${context.watch<CountryProvider>().flag} ${context.watch<CountryProvider>().countryName}',
            cs: cs,
            trailing: const Icon(Icons.chevron_right, size: 20),
            onTap: () async {
              final result = await context.push<String>('/country-picker');
              if (result != null) context.read<CountryProvider>().setCountry(result);
            },
          ),
          const SizedBox(height: 28),
          // Section Données — sauvegarde et restauration
          SectionHeader(label: l10n.data, color: cs.onSurface),
          const SizedBox(height: 8),
          _BackupRestoreSection(cs: cs),
          const SizedBox(height: 28),
          // Section Contact
          SectionHeader(label: l10n.contact, color: cs.onSurface),
          const SizedBox(height: 8),
          _ContactSection(cs: cs),
          const SizedBox(height: 28),
          // Section À propos
          SectionHeader(label: l10n.about, color: cs.onSurface),
          const SizedBox(height: 8),
          _AboutSection(cs: cs),
        ],
      ),
    );
  }
}

/// Option de sélection pour la langue ou la devise, avec indicateur visuel de l'élément sélectionné.
class _LangOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final String code;
  final String groupValue;
  final ColorScheme cs;
  final VoidCallback onChanged;

  const _LangOption({required this.icon, required this.label, required this.code, required this.groupValue, required this.cs, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final selected = code == groupValue;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: MenuTile(
        icon: icon,
        label: label,
        onTap: onChanged,
        cs: cs,
        iconColor: selected ? cs.primary : null,
        labelColor: selected ? cs.onSurface : null,
        trailing: selected ? Icon(Icons.check, color: cs.primary, size: 20) : null,
      ),
    );
  }
}

/// Section d'affichage des coordonnées de contact génériques.
class _ContactSection extends StatelessWidget {
  final ColorScheme cs;
  const _ContactSection({required this.cs});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(14)),
      child: Column(
        children: [
          _ContactRow(icon: Icons.email_outlined, text: l10n.contact, cs: cs),
        ],
      ),
    );
  }
}

/// Ligne de contact avec une icône et un texte sélectionnable.
class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final ColorScheme cs;
  const _ContactRow({required this.icon, required this.text, required this.cs});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: cs.secondary),
        const SizedBox(width: 12),
        Expanded(
          child: SelectableText(text, style: TextStyle(color: cs.onSurface.withValues(alpha: 0.8), fontSize: 13)),
        ),
      ],
    );
  }
}

/// Section "À propos" affichant le nom, la version et une description détaillée
/// des fonctionnalités de l'application, avec un contenu repliable.
class _AboutSection extends StatefulWidget {
  final ColorScheme cs;
  const _AboutSection({required this.cs});
  @override
  State<_AboutSection> createState() => _AboutSectionState();
}

class _AboutSectionState extends State<_AboutSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: widget.cs.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          // En-tête cliquable pour déplier/replier
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: widget.cs.onSurface.withValues(alpha: 0.6), size: 22),
                  const SizedBox(width: 14),
                  Text('DafatirPro', style: TextStyle(color: widget.cs.onSurface, fontSize: 15, fontWeight: FontWeight.w500)),
                  const Spacer(),
                  Text('v1.0.0', style: TextStyle(color: widget.cs.onSurface.withValues(alpha: 0.4), fontSize: 13)),
                  const SizedBox(width: 8),
                  // Flèche animée qui tourne quand le contenu est déplié
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(Icons.expand_more, color: widget.cs.onSurface.withValues(alpha: 0.3)),
                  ),
                ],
              ),
            ),
          ),
          // Contenu dépliable avec animation de fondu
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(),
                  const SizedBox(height: 8),
                  Text(
                    'DafatirPro est une application de gestion financière personnelle '
                    'qui vous permet de suivre vos revenus et dépenses dans plusieurs cahiers.',
                    style: TextStyle(color: widget.cs.onSurface.withValues(alpha: 0.7), fontSize: 14, height: 1.5),
                  ),
                  const SizedBox(height: 16),
                  _Bullet(icon: Icons.book_outlined, text: 'Créer et gérer plusieurs cahiers', cs: widget.cs),
                  _Bullet(icon: Icons.arrow_upward_rounded, text: 'Enregistrer des revenus et dépenses', cs: widget.cs),
                  _Bullet(icon: Icons.search, text: 'Rechercher et filtrer vos écritures', cs: widget.cs),
                  _Bullet(icon: Icons.bar_chart_rounded, text: 'Visualiser des statistiques', cs: widget.cs),
                  _Bullet(icon: Icons.repeat, text: 'Gérer des opérations récurrentes', cs: widget.cs),
                  _Bullet(icon: Icons.monetization_on_outlined, text: 'Définir des budgets par cahier', cs: widget.cs),
                  _Bullet(icon: Icons.file_download_outlined, text: 'Exporter en CSV et PDF', cs: widget.cs),
                  _Bullet(icon: Icons.backup_outlined, text: 'Sauvegarder et restaurer vos données', cs: widget.cs),
                  const SizedBox(height: 16),
                  Text('Privilèges requis', style: TextStyle(color: widget.cs.onSurface, fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  _Bullet(icon: Icons.storage, text: 'Stockage local — toutes les données restent sur votre appareil', cs: widget.cs),
                  _Bullet(icon: Icons.share_outlined, text: 'Partage — pour exporter des fichiers CSV, PDF et sauvegardes', cs: widget.cs),
                  const SizedBox(height: 12),
                  Text(
                    'Aucune connexion internet requise. Vos données ne quittent jamais votre téléphone.',
                    style: TextStyle(color: widget.cs.onSurface.withValues(alpha: 0.5), fontSize: 12, fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
            crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 250),
          ),
        ],
      ),
    );
  }
}

/// Élément d'une liste à puces avec icône, utilisé dans la section "À propos".
class _Bullet extends StatelessWidget {
  final IconData icon;
  final String text;
  final ColorScheme cs;
  const _Bullet({required this.icon, required this.text, required this.cs});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: cs.secondary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: TextStyle(color: cs.onSurface.withValues(alpha: 0.7), fontSize: 13)),
          ),
        ],
      ),
    );
  }
}



/// Option de thème (Sombre, Clair, Système) avec indicateur visuel de sélection.
class _ThemeOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final ThemeMode value;
  final ThemeMode groupValue;
  final ValueChanged<ThemeMode> onChanged;
  final ColorScheme cs;

  const _ThemeOption({required this.icon, required this.label, required this.value, required this.groupValue, required this.onChanged, required this.cs});

  @override
  Widget build(BuildContext context) {
    final selected = value == groupValue;
    final primary = cs.primary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GestureDetector(
        onTap: () => onChanged(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: selected ? primary.withValues(alpha: 0.2) : cs.surface,
            borderRadius: BorderRadius.circular(14),
            border: selected ? Border.all(color: primary, width: 1.5) : null,
          ),
          child: Row(
            children: [
              Icon(icon, color: selected ? primary : cs.onSurface.withValues(alpha: 0.54), size: 22),
              const SizedBox(width: 14),
              Text(label, style: TextStyle(
                color: selected ? cs.onSurface : cs.onSurface.withValues(alpha: 0.7),
                fontWeight: selected ? FontWeight.bold : FontWeight.normal, fontSize: 15,
              )),
              const Spacer(),
              if (selected) Icon(Icons.check, color: primary, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}



/// Section de sauvegarde et restauration avec deux tuiles : Sauvegarder et Restaurer.
class _BackupRestoreSection extends StatelessWidget {
  final ColorScheme cs;
  const _BackupRestoreSection({required this.cs});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        MenuTile(
          icon: Icons.backup_outlined, label: l10n.backup,
          onTap: () => BackupHelper.backup(context), cs: cs,
        ),
        const SizedBox(height: 8),
        MenuTile(
          icon: Icons.restore_outlined, label: l10n.restore,
          onTap: () => BackupHelper.restore(context), cs: cs,
        ),
      ],
    );
  }
}
