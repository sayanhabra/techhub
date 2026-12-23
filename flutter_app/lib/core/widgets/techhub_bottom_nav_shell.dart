import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Responsive persistent navigation shell using [NavigationBar] on phones
/// and [NavigationRail] on wide / tablet viewports.
class TechHubBottomNavShell extends StatelessWidget {
  const TechHubBottomNavShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onDestinationSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isWide = MediaQuery.sizeOf(context).width >= 720;

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _onDestinationSelected,
              labelType: NavigationRailLabelType.all,
              destinations: [
                NavigationRailDestination(
                  icon: const TechHubIcon(AppIcons.home),
                  selectedIcon: const TechHubIcon(AppIcons.homeFilled),
                  label: Text(l10n.home),
                ),
                NavigationRailDestination(
                  icon: const TechHubIcon(AppIcons.explore),
                  selectedIcon: const TechHubIcon(AppIcons.exploreFilled),
                  label: Text(l10n.explore),
                ),
                NavigationRailDestination(
                  icon: const TechHubIcon(AppIcons.favorites),
                  selectedIcon: const TechHubIcon(AppIcons.favoritesFilled),
                  label: Text(l10n.favorites),
                ),
                NavigationRailDestination(
                  icon: const TechHubIcon(AppIcons.profile),
                  selectedIcon: const TechHubIcon(AppIcons.profileFilled),
                  label: Text(l10n.profile),
                ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: navigationShell),
          ],
        ),
      );
    }

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _onDestinationSelected,
        destinations: [
          NavigationDestination(
            icon: const TechHubIcon(AppIcons.home),
            selectedIcon: const TechHubIcon(AppIcons.homeFilled),
            label: l10n.home,
          ),
          NavigationDestination(
            icon: const TechHubIcon(AppIcons.explore),
            selectedIcon: const TechHubIcon(AppIcons.exploreFilled),
            label: l10n.explore,
          ),
          NavigationDestination(
            icon: const TechHubIcon(AppIcons.favorites),
            selectedIcon: const TechHubIcon(AppIcons.favoritesFilled),
            label: l10n.favorites,
          ),
          NavigationDestination(
            icon: const TechHubIcon(AppIcons.profile),
            selectedIcon: const TechHubIcon(AppIcons.profileFilled),
            label: l10n.profile,
          ),
        ],
      ),
    );
  }
}
