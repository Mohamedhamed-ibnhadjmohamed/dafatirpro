import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../core/responsive.dart';
import '../../l10n/app_localizations.dart';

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
    final cs = Theme.of(context).colorScheme;
    final wide = isTablet(context) || isDesktop(context);
    final location = GoRouterState.of(context).uri.toString();
    final tab = _tabForLocation(location);
    final l10n = AppLocalizations.of(context);

    final destinations = [
      _NavItem(icon: Icons.home_outlined, activeIcon: Icons.home, label: l10n.home),
      _NavItem(icon: Icons.book_outlined, activeIcon: Icons.book, label: l10n.ledgers),
      _NavItem(icon: Icons.bar_chart_outlined, activeIcon: Icons.bar_chart, label: l10n.statistics),
      _NavItem(icon: Icons.person_outline, activeIcon: Icons.person, label: l10n.profile),
    ];

    return Scaffold(
      body: Row(
        children: [
          if (wide)
            NavigationRail(
              selectedIndex: tab,
              onDestinationSelected: (i) => _onTabSelected(i, context),
              labelType: NavigationRailLabelType.all,
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Icon(Icons.account_balance_wallet, color: cs.secondary, size: 32),
              ),
              destinations: destinations.map((d) => NavigationRailDestination(
                icon: Icon(d.icon),
                selectedIcon: Icon(d.activeIcon),
                label: Text(d.label),
              )).toList(),
            ),
          Expanded(
            child: Stack(
              children: [
                RepaintBoundary(child: child),
                Positioned(
                  right: 12,
                  top: MediaQuery.of(context).padding.top + 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: cs.onSurface.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.wifi_off_rounded, size: 10, color: Colors.white),
                        const SizedBox(width: 4),
                        Text(l10n.offline, style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: !wide
          ? NavigationBar(
              selectedIndex: tab,
              onDestinationSelected: (i) => _onTabSelected(i, context),
              destinations: destinations.asMap().entries.map((e) {
                final i = e.key;
                final d = e.value;
                return NavigationDestination(
                  icon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Icon(d.icon, key: ValueKey('${d.label}-outlined-$i')),
                  ),
                  selectedIcon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Icon(d.activeIcon, key: ValueKey('${d.label}-filled-$i')),
                  ),
                  label: d.label,
                );
              }).toList(),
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

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _NavItem({required this.icon, required this.activeIcon, required this.label});
}
