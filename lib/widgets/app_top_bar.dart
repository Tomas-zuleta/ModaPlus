import 'package:flutter/material.dart';

import 'brand_title.dart';

class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  final int cartCount;
  final VoidCallback? onCartTap;
  const AppTopBar({super.key, this.cartCount = 0, this.onCartTap});
  @override
  Size get preferredSize => const Size.fromHeight(64);
  @override
  Widget build(BuildContext context) => AppBar(
    toolbarHeight: 64,
    title: const BrandTitle(),
    titleSpacing: 16,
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
                    color: const Color(0xFFEDF3F0),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.local_mall_outlined,
                    size: 21,
                    color: Color(0xFF286446),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
  );
}
