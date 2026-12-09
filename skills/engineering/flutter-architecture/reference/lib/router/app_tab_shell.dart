import 'package:flutter/material.dart';
import 'package:flutter_example/app/locale/app_localizations.dart';
import 'package:go_router/go_router.dart';

/// Top-level tabs, in the order of the StatefulShellRoute branches.
enum AppTab {
  sample(icon: Icons.list, labelKey: 'tab_sample'),
  sampleInvite(icon: Icons.mail, labelKey: 'tab_sample_invite'),
  setting(icon: Icons.settings, labelKey: 'tab_setting');

  const AppTab({required this.icon, required this.labelKey});

  final IconData icon;
  final String labelKey;
}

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
              key: ValueKey('tab-${tab.name}'),
              icon: Icon(tab.icon),
              label: tab.labelKey.tr(context),
            ),
        ],
      ),
    );
  }
}
