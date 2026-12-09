import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:modaplus/data/app_store.dart';
import 'package:modaplus/models/cart_item.dart';
import 'package:modaplus/models/product.dart';
import 'package:modaplus/pages/cart_page.dart';
import 'package:modaplus/utils/app_theme.dart';

void main() {
  const product = Product(
    id: 'cart-test',
    name: 'Chaqueta urbana',
    sku: 'MP-01',
    category: 'Chaquetas',
    price: 100000,
    stock: 2,
    description: 'Prenda de prueba',
    sizes: ['M'],
    colors: [ProductColor('Negro', Colors.black)],
    tone: Colors.black,
    variantId: 1,
  );
  setUp(() {
    AppStore.instance.clearCart();
    AppStore.instance.addToCart(
      CartItem(
        product: product,
        size: 'M',
        color: product.colors.first,
        quantity: 1,
      ),
    );
  });
  tearDown(AppStore.instance.clearCart);

  testWidgets(
    'Actualiza cantidades y conserva la confirmación al quitar una prenda',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(theme: modaPlusTheme(), home: const CartPage()),
      );
      await tester.tap(find.byTooltip('Aumentar cantidad'));
      await tester.pumpAndSettle();
      expect(AppStore.instance.cartCount, 2);
      expect(AppStore.instance.cartTotal, 200000);
      expect(
        tester
            .widget<IconButton>(find.byWidgetPredicate((widget) => widget is IconButton && widget.tooltip == 'Aumentar cantidad'))
            .onPressed,
        isNull,
      );
      await tester.tap(find.byTooltip('Quitar prenda'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Conservar'));
      await tester.pumpAndSettle();
      expect(AppStore.instance.cart, isNotEmpty);
      await tester.tap(find.byTooltip('Quitar prenda'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Quitar'));
      await tester.pumpAndSettle();
      expect(AppStore.instance.cart, isEmpty);
      expect(find.text('Aquí empieza tu próximo look.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('El carrito admite pantalla estrecha y texto ampliado', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: modaPlusTheme(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.5)),
          child: child!,
        ),
        home: const CartPage(),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Continuar al pago'), findsOneWidget);
  });
}
