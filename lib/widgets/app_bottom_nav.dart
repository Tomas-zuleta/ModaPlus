import 'package:flutter/material.dart';

class NavItemData {
  final IconData icon, activeIcon;
  final String label;
  const NavItemData(this.icon, this.activeIcon, this.label);
}

class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<NavItemData> items;
  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.items = clientItems,
  });
  static const clientItems = [
    NavItemData(Icons.home_outlined, Icons.home, 'Inicio'),
    NavItemData(Icons.grid_view_outlined, Icons.grid_view, 'Catálogo'),
    NavItemData(Icons.receipt_long_outlined, Icons.receipt_long, 'Pedidos'),
    NavItemData(Icons.person_outline, Icons.person, 'Mi cuenta'),
  ];
  String _label(String value) {
    final s = value.toLowerCase();
    return s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
  }

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      border: Border(top: BorderSide(color: Color(0xFFE2E8E5))),
    ),
    child: NavigationBar(
      height: 76,
      selectedIndex: currentIndex,
      onDestinationSelected: onTap,
      destinations: [
        for (final item in items)
          NavigationDestination(
            icon: Icon(item.icon),
            selectedIcon: Icon(item.activeIcon),
            label: _label(item.label),
          ),
      ],
    ),
  );
}
