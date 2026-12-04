import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/locale/app_localizations.dart';

/// Top-level tabs, in display order. The order matches the
/// `StatefulShellRoute` branches in `go_router_config.dart`.
enum AppTab {
  news(
    icon: Icons.article_outlined,
    selectedIcon: Icons.article,
    labelKey: 'tab.news',
  ),
  settings(
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings,
    labelKey: 'tab.settings',
  );

  const AppTab({
    required this.icon,
    required this.selectedIcon,
    required this.labelKey,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String labelKey;
}

/// The TabBar scaffold around the `StatefulShellRoute.indexedStack` branches.
///
/// Switching tabs is shell plumbing (`goBranch` keeps each tab's stack), not a
/// destination, so it stays inside the router layer. Re-selecting the current
/// tab pops it back to its root.
class AppTabShell extends StatelessWidget {
  const AppTabShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: [
          for (final tab in AppTab.values)
            NavigationDestination(
              key: ValueKey('tab_${tab.name}'),
              icon: Icon(tab.icon),
              selectedIcon: Icon(tab.selectedIcon),
              label: context.tr(tab.labelKey),
            ),
        ],
      ),
    );
  }
}
