import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:modaplus/pages/explore_view.dart';
import 'package:modaplus/pages/catalog_view.dart';
import 'package:modaplus/pages/orders_view.dart';
import 'package:modaplus/pages/client_plans_page.dart';
import 'package:modaplus/models/product.dart';
import 'package:modaplus/utils/app_theme.dart';

Future<void> pull(WidgetTester tester) async {
  await tester.dragFrom(const Offset(24, 80), const Offset(0, 650));
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('Inicio vuelve a consultar al deslizar hacia abajo', (
    tester,
  ) async {
    var calls = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: modaPlusTheme(),
        home: Scaffold(
          body: ExploreView(
            onOpenCategory: (_) {},
            loadProducts: () async {
              calls++;
              return <Product>[];
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(calls, 1);
    await pull(tester);
    await tester.pumpAndSettle();
    expect(calls, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'El catálogo vacío permite recargar y muestra el resultado nuevo',
    (tester) async {
      var calls = 0;
      final next = Completer<List<Product>>();
      await tester.pumpWidget(
        MaterialApp(
          theme: modaPlusTheme(),
          home: Scaffold(
            body: CatalogView(
              loadProducts: () {
                calls++;
                return calls == 1 ? Future.value([]) : next.future;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await pull(tester);
      expect(calls, 2);
      expect(find.byType(RefreshProgressIndicator), findsOneWidget);
      next.complete(const [
        Product(
          id: 'new',
          name: 'Prenda recién publicada',
          sku: 'NUEVA',
          category: 'Chaquetas',
          price: 100000,
          stock: 1,
          description: '',
          sizes: ['M'],
          colors: [ProductColor('Negro', Colors.black)],
          tone: Colors.black,
          variantId: 1,
        ),
      ]);
      await tester.pumpAndSettle();
      expect(find.text('Prenda recién publicada'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Pedidos se puede recargar sin registros y recupera un fallo de conexión',
    (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: modaPlusTheme(),
          home: Scaffold(
            body: OrdersView(
              onlyMine: true,
              loadOrders: () async {
                calls++;
                if (calls == 2) throw StateError('Sin conexión');
                return calls == 1
                    ? []
                    : [
                        {
                          'id_venta': 42,
                          'estado': 'APROBADA',
                          'total_venta': 100000,
                          'fecha_venta': '2026-11-15',
                        },
                      ];
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await pull(tester);
      await tester.pumpAndSettle();
      expect(calls, 2);
      expect(find.text('No pudimos cargar los pedidos.'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await pull(tester);
      await tester.pumpAndSettle();
      expect(calls, 3);
      expect(find.text('Pedido #42'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Reservas sin planes vuelve a consultar al deslizar', (
    tester,
  ) async {
    var calls = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: modaPlusTheme(),
        home: ClientPlansPage(
          loadPlans: () async {
            calls++;
            return [];
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await pull(tester);
    await tester.pumpAndSettle();
    expect(calls, 2);
    expect(tester.takeException(), isNull);
  });
}
