import 'package:flutter/material.dart';

import '../data/catalog_data.dart';
import '../data/demo_images.dart';
import '../models/product.dart';

class ProductImage extends StatelessWidget {
  final Product product;
  final double? height;
  final double iconSize;
  final BoxFit fit;
  const ProductImage({
    super.key,
    required this.product,
    this.height,
    this.iconSize = 64,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    // Prioridad a las imágenes del catálogo real. Las imágenes de prueba
    // solo se utilizan en productos locales sin variante de Supabase.
    final candidate = product.variantId == null
        ? DemoImages.products[product.id]
        : product.imageUrl;
    final uri = candidate == null ? null : Uri.tryParse(candidate);
    final url = uri != null && uri.scheme == 'https' && uri.host.isNotEmpty
        ? candidate
        : null;
    return Container(
      height: height,
      width: double.infinity,
      color: const Color(0xFFE8ECEA),
      child: url == null
          ? _placeholder()
          : Image.network(
              url,
              fit: fit,
              width: double.infinity,
              height: height,
              semanticLabel: 'Imagen de ${product.name}',
              loadingBuilder: (context, child, progress) => progress == null
                  ? child
                  : Stack(
                      fit: StackFit.expand,
                      children: [
                        _placeholder(),
                        const Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ],
                    ),
              errorBuilder: (context, error, stackTrace) => _placeholder(),
            ),
    );
  }

  Widget _placeholder() => ColoredBox(
    color: const Color(0xFFE8ECEA),
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            categoryIcon(product.category),
            size: iconSize.clamp(24, 48),
            color: const Color(0xFF8A9B92),
          ),
          const SizedBox(height: 8),
          const Text(
            'Imagen no disponible',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: Color(0xFF526174)),
          ),
        ],
      ),
    ),
  );
}
