import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../features/city/city_detail_page.dart';
import '../features/home/home_page.dart';
import '../features/profile/profile_page.dart';
import '../features/tools/tools_page.dart';

/// 底部导航：4 项，全应用共用一份。
/// 切换用 pushReplacementNamed，避免来回切 tab 把栈堆起来。
class WBottomNav extends StatelessWidget {
  const WBottomNav({super.key, required this.currentIndex});

  final int currentIndex;

  static const _items = [
    _NavItem(
      icon: Icons.explore_outlined,
      selected: Icons.explore,
      label: 'explore',
      route: HomePage.route,
    ),
    _NavItem(
      icon: Icons.place_outlined,
      selected: Icons.place,
      label: 'city',
      route: CityDetailPage.route,
    ),
    _NavItem(
      icon: Icons.build_outlined,
      selected: Icons.build,
      label: 'tools',
      route: ToolsPage.route,
    ),
    _NavItem(
      icon: Icons.person_outline,
      selected: Icons.person,
      label: 'me',
      route: ProfilePage.route,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: (i) {
        if (i == currentIndex) return;
        Navigator.of(context).pushReplacementNamed(_items[i].route);
      },
      destinations: [
        for (final it in _items)
          NavigationDestination(
            icon: Icon(it.icon),
            selectedIcon: Icon(it.selected),
            label: context.tr(it.label),
          ),
      ],
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.icon,
    required this.selected,
    required this.label,
    required this.route,
  });

  final IconData icon;
  final IconData selected;
  final String label;
  final String route;
}
