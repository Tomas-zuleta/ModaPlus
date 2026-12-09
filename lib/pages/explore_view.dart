import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/real_catalog_service.dart';
import '../widgets/product_image.dart';
import '../utils/app_colors.dart';
import '../utils/format.dart';
import 'product_detail_page.dart';
import '../widgets/app_refresh.dart';

class ExploreView extends StatefulWidget {
  final ValueChanged<String?> onOpenCategory;
  final Future<List<Product>>? products;
  final Future<List<Product>> Function()? loadProducts;
  const ExploreView({
    super.key,
    required this.onOpenCategory,
    this.products,
    this.loadProducts,
  });
  @override
  State<ExploreView> createState() => _ExploreViewState();
}

class _ExploreViewState extends State<ExploreView> {
  late Future<List<Product>> _products = _load();
  Future<List<Product>> _load() =>
      widget.loadProducts?.call() ??
      widget.products ??
      RealCatalogService.instance.load();
  Future<void> _refresh() async {
    final next = _load();
    setState(() {
      _products = next;
    });
    await next;
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Product>>(
    future: _products,
    builder: (context, snapshot) {
      final products = snapshot.data ?? <Product>[];
      final categories = products.map((p) => p.category).toSet().toList()
        ..sort();
      final featured = products.isEmpty ? null : products.first;
      return AppRefresh(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: const Color(0xFFEDF3F0),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'MODA PARA CUERPOS REALES',
                          style: TextStyle(
                            fontSize: 11,
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF286446),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'TU ESTILO.\nSIN LÍMITES.',
                          style: TextStyle(
                            fontFamily: 'ArchivoBlack',
                            fontSize: 38,
                            height: 1.05,
                            letterSpacing: -1.4,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Prendas que van contigo. Descubre lo nuevo y elige cómo llevarlo.',
                          style: TextStyle(
                            fontSize: 15,
                            height: 1.5,
                            color: Color(0xFF526174),
                          ),
                        ),
                        const SizedBox(height: 22),
                        FilledButton.icon(
                          onPressed: () => widget.onOpenCategory(null),
                          icon: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                          ),
                          label: const Text('Explorar catálogo'),
                        ),
                      ],
                    ),
                  ),
                  if (featured != null)
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProductDetailPage(product: featured),
                        ),
                      ),
                      child: Stack(
                        children: [
                          ProductImage(product: featured, height: 240),
                          Positioned(
                            bottom: 16,
                            left: 16,
                            right: 16,
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: .96),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      featured.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    formatCop(featured.price),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'A tu manera',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                TextButton(
                  onPressed: () => widget.onOpenCategory(null),
                  child: const Text('Ver todo'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (snapshot.connectionState != ConnectionState.done)
              const LinearProgressIndicator(),
            if (snapshot.hasError)
              const Text(
                'No pudimos cargar las categorías. Abre el catálogo para reintentar.',
              ),
            for (final category in categories)
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 8,
                  ),
                  leading: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: .08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.checkroom_outlined,
                      color: AppColors.primary,
                    ),
                  ),
                  title: Text(
                    category,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text('Encuentra tu combinación'),
                  trailing: const Icon(Icons.arrow_forward_rounded, size: 20),
                  onTap: () => widget.onOpenCategory(category),
                ),
              ),
            const SizedBox(height: 16),
            const Row(
              children: [
                Icon(
                  Icons.storefront_outlined,
                  size: 20,
                  color: AppColors.primary,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Compra desde aquí y recoge en nuestra tienda.',
                    style: TextStyle(fontSize: 13, color: Color(0xFF526174)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      );
    },
  );
}
