import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_theme.dart';
import '../../core/responsive.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/carnet_ui.dart';

class MainShell extends StatelessWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  int _tabForLocation(String location) {
    if (location.startsWith('/ledgers')) return 1;
    if (location.startsWith('/statistics')) return 2;
    if (location.startsWith('/profile')) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final wide = isTablet(context) || isDesktop(context);
    final location = GoRouterState.of(context).uri.toString();
    final tab = _tabForLocation(location);
    final l10n = AppLocalizations.of(context);

    final destinations = [
      _NavItem(
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
        label: l10n.home,
      ),
      _NavItem(
        icon: Icons.menu_book_outlined,
        activeIcon: Icons.menu_book_rounded,
        label: l10n.ledgers,
      ),
      _NavItem(
        icon: Icons.insights_outlined,
        activeIcon: Icons.insights_rounded,
        label: l10n.statistics,
      ),
      _NavItem(
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
        label: l10n.profile,
      ),
    ];

    return Scaffold(
      backgroundColor: palette.paper,
      body: Row(
        children: [
          if (wide)
            _CarnetRail(
              tab: tab,
              destinations: destinations,
              onSelected: (i) => _onTabSelected(i, context),
              onSettings: () => context.push('/settings'),
            ),
          Expanded(
            child: RepaintBoundary(
              child: ColoredBox(color: palette.paper, child: child),
            ),
          ),
        ],
      ),
      bottomNavigationBar: !wide
          ? _CarnetBottomBar(
              tab: tab,
              destinations: destinations,
              onSelected: (i) => _onTabSelected(i, context),
            )
          : null,
    );
  }

  void _onTabSelected(int tabIndex, BuildContext context) {
    HapticFeedback.lightImpact();
    final routes = ['/home', '/ledgers', '/statistics', '/profile'];
    context.go(routes[tabIndex]);
  }
}

class _CarnetBottomBar extends StatelessWidget {
  final int tab;
  final List<_NavItem> destinations;
  final ValueChanged<int> onSelected;

  const _CarnetBottomBar({
    required this.tab,
    required this.destinations,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: palette.card,
        border: Border(top: BorderSide(color: palette.rule)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 4),
          child: Row(
            children: [
              for (var i = 0; i < destinations.length; i++)
                Expanded(
                  child: _BottomTab(
                    item: destinations[i],
                    selected: tab == i,
                    onTap: () => onSelected(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomTab extends StatelessWidget {
  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  const _BottomTab({
    required this.item,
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
      label: item.label,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: 52,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              if (selected)
                Positioned(
                  top: -7,
                  child: Container(
                    width: 20,
                    height: 2,
                    decoration: BoxDecoration(
                      color: palette.accent,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    selected ? item.activeIcon : item.icon,
                    size: 21,
                    color: color,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: color,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.1,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CarnetRail extends StatelessWidget {
  final int tab;
  final List<_NavItem> destinations;
  final ValueChanged<int> onSelected;
  final VoidCallback onSettings;

  const _CarnetRail({
    required this.tab,
    required this.destinations,
    required this.onSelected,
    required this.onSettings,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: 92,
      decoration: BoxDecoration(
        color: palette.card,
        border: Border(right: BorderSide(color: palette.rule)),
      ),
      child: SafeArea(
        right: false,
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 18, bottom: 26),
              child: BrandMark(size: 40),
            ),
            for (var i = 0; i < destinations.length; i++)
              _RailDestination(
                item: destinations[i],
                selected: tab == i,
                onTap: () => onSelected(i),
              ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: IconButton(
                tooltip: AppLocalizations.of(context).settings,
                onPressed: onSettings,
                icon: const Icon(Icons.settings_outlined, size: 21),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RailDestination extends StatelessWidget {
  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  const _RailDestination({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      onTap: onTap,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Material(
          color: selected ? palette.accentSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              height: 62,
              width: 72,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    selected ? item.activeIcon : item.icon,
                    size: 21,
                    color: selected ? palette.accent : palette.ink3,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: selected ? palette.accent : palette.ink3,
                      fontSize: 10,
                      letterSpacing: 0.1,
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

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}
