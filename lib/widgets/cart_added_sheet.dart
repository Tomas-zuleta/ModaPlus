import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../models/product.dart';
import '../utils/format.dart';
import 'primary_button.dart';
import 'product_image.dart';
import '../pages/cart_page.dart';

Future<void> showCartAddedSheet(
  BuildContext context,
  Product product,
  int quantity,
) async {
  final open = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) => SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Color(0xFFE3F0E8),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: Color(0xFF286446),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Una buena elección.',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -.5,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Cerrar',
                  onPressed: () => Navigator.pop(sheetContext),
                  icon: const Icon(Icons.close, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Tu prenda ya está en la selección.',
              style: TextStyle(fontSize: 14, color: Color(0xFF526174)),
            ),
            const SizedBox(height: 22),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 86,
                    height: 108,
                    child: ProductImage(product: product, fit: BoxFit.contain),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${product.sizes.join(' / ')} · ${product.colors.map((c) => c.name).join(' / ')}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF526174),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$quantity ${quantity == 1 ? 'prenda' : 'prendas'} · ${formatCop(product.price * quantity)}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 32),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Total de tu selección',
                    style: TextStyle(fontSize: 14),
                  ),
                ),
                Text(
                  formatCop(AppStore.instance.cartTotal),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            PrimaryButton(
              text: 'Ver mi selección',
              onPressed: () => Navigator.pop(sheetContext, true),
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: () => Navigator.pop(sheetContext),
                child: const Text('Seguir explorando'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  if (open == true && context.mounted) {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CartPage()),
    );
  }
}
