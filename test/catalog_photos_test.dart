import 'package:flutter_test/flutter_test.dart';
import 'package:modaplus/services/real_catalog_service.dart';

void main() {
  test('Usa la foto principal cuando la variante no tiene imagen', () {
    expect(
      RealCatalogService.resolveProductImage(
        null,
        'https://example.com/prenda.jpg',
      ),
      'https://example.com/prenda.jpg',
    );
    expect(
      RealCatalogService.resolveProductImage(
        '',
        'https://example.com/prenda.jpg',
      ),
      'https://example.com/prenda.jpg',
    );
  });
  test(
    'Conserva la foto específica y resuelve recursos relativos de la web',
    () {
      expect(
        RealCatalogService.resolveProductImage(
          'https://example.com/talla.jpg',
          'https://example.com/prenda.jpg',
        ),
        'https://example.com/talla.jpg',
      );
      expect(
        RealCatalogService.resolveProductImage('/prenda.jpg', null),
        'https://modaplus.store/prenda.jpg',
      );
      expect(
        RealCatalogService.resolveProductImage(
          'javascript:alert(1)',
          'https://example.com/prenda.jpg',
        ),
        'https://example.com/prenda.jpg',
      );
    },
  );
}
