import 'package:flutter/material.dart';

import '../utils/app_colors.dart';

class NavItemData {
  final IconData icon, activeIcon;
  final String label;
  const NavItemData(this.icon, this.activeIcon, this.label);
}

class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<NavItemData> items;
  final bool clientStyle;
  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.items = clientItems,
    this.clientStyle = false,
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
  Widget build(BuildContext context) {
    final primary = clientStyle
        ? AppColors.clientPrimary
        : const Color(0xFF286446);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: clientStyle
                ? AppColors.clientCardBorder
                : const Color(0xFFE2E8E5),
          ),
        ),
      ),
      child: NavigationBar(
        height: 76,
        selectedIndex: currentIndex,
        onDestinationSelected: onTap,
        indicatorColor: clientStyle
            ? AppColors.clientPrimary.withValues(alpha: 0.15)
            : const Color(0xFFDFF4E8),
        destinations: [
          for (final item in items)
            NavigationDestination(
              icon: Icon(item.icon, color: const Color(0xFF64748B)),
              selectedIcon: Icon(item.activeIcon, color: primary),
              label: _label(item.label),
            ),
        ],
      ),
    );
  }
}
