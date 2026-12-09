import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import 'brand_title.dart';

class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  final int cartCount;
  final VoidCallback? onCartTap;
  final bool clientStyle;
  const AppTopBar({
    super.key,
    this.cartCount = 0,
    this.onCartTap,
    this.clientStyle = false,
  });
  @override
  Size get preferredSize => const Size.fromHeight(64);
  @override
  Widget build(BuildContext context) {
    final ink = clientStyle
        ? AppColors.clientTextDark
        : AppColors.textDark;
    final badgeBg = clientStyle
        ? AppColors.clientPanel
        : const Color(0xFFEDF3F0);
    final badgeColor = clientStyle
        ? AppColors.clientPrimaryDark
        : const Color(0xFF286446);
    return AppBar(
      toolbarHeight: 64,
      title: const BrandTitle(),
      titleSpacing: 16,
      backgroundColor: Colors.white,
      foregroundColor: ink,
      elevation: 0,
      actions: onCartTap == null
          ? null
          : [
              IconButton(
                tooltip: 'Abrir carrito',
                onPressed: onCartTap,
                icon: Badge(
                  isLabelVisible: cartCount > 0,
                  label: Text('$cartCount'),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.local_mall_outlined,
                      size: 21,
                      color: badgeColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],
    );
  }
}
