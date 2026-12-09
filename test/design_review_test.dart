import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:modaplus/models/product.dart';
import 'package:modaplus/pages/auth_page.dart';
import 'package:modaplus/pages/catalog_view.dart';
import 'package:modaplus/pages/client_plans_page.dart';
import 'package:modaplus/pages/settings_page.dart';
import 'package:modaplus/pages/orders_view.dart';
import 'package:modaplus/pages/payment_submission_page.dart';
import 'package:modaplus/pages/profile_view.dart';
import 'package:modaplus/pages/product_detail_page.dart';
import 'package:modaplus/data/app_store.dart';
import 'package:modaplus/models/user_role.dart';
import 'package:modaplus/models/cart_item.dart';
import 'package:modaplus/pages/cart_page.dart';
import 'package:modaplus/utils/app_theme.dart';
import 'package:modaplus/widgets/app_top_bar.dart';
import 'package:modaplus/widgets/app_bottom_nav.dart';

class _Images extends Fake implements HttpClient {
  final List<int> bytes;
  _Images(this.bytes);
  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _Request(bytes);
}

class _Request extends Fake implements HttpClientRequest {
  final List<int> bytes;
  _Request(this.bytes);
  @override
  Future<HttpClientResponse> close() async => _Response(bytes);
}

class _Response extends Stream<List<int>> implements HttpClientResponse {
  final List<int> bytes;
  _Response(this.bytes);
  @override
  int get statusCode => 200;
  @override
  int get contentLength => bytes.length;
  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;
  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int>)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => Stream.value(bytes).listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    for (final pair in [
      ('WorkSans', 'WorkSans.ttf'),
      ('ArchivoBlack', 'ArchivoBlack-Regular.ttf'),
    ]) {
      final loader = FontLoader(pair.$1)
        ..addFont(rootBundle.load('assets/fonts/${pair.$2}'));
      await loader.load();
    }
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
  });
  const imageUrl = 'https://fixture.example/catalog.jpg';
  const products = [
    Product(
      id: 'review-1',
      name: 'Chaqueta urbana',
      sku: 'MP-01',
      category: 'Chaquetas',
      price: 129900,
      stock: 10,
      description: 'Una prenda que va contigo.',
      sizes: ['M'],
      colors: [ProductColor('Negro', Colors.black)],
      tone: Colors.black,
      variantId: 1,
      imageUrl: imageUrl,
    ),
    Product(
      id: 'review-2',
      name: 'Chaqueta esencial',
      sku: 'MP-02',
      category: 'Chaquetas',
      price: 99900,
      stock: 5,
      description: 'Estilo para todos los días.',
      sizes: ['L'],
      colors: [ProductColor('Verde', Colors.green)],
      tone: Colors.green,
      variantId: 2,
      imageUrl: imageUrl,
    ),
  ];
  final cases = <String, Widget Function()>{
    'acceso': () => const AuthPage(),
    'registro': () => const AuthPage(),
    'catalogo': () => Scaffold(
      appBar: const AppTopBar(),
      body: CatalogView(products: Future.value(products)),
      bottomNavigationBar: AppBottomNav(currentIndex: 1, onTap: (_) {}),
    ),
    'reservas': () => ClientPlansPage(
      plans: Future.value([
        {
          'id_plan_separe': 21,
          'estado': 'ACTIVO',
          'fecha_vencimiento': '2027-01-15',
          'detalles_plan_separe': [
            {'cantidad': 1, 'precio_unitario': 180000},
          ],
          'abonos_separe': [
            {'valor_abono': 60000, 'estado': 'ACTIVO'},
          ],
          'solicitudes_abono_online': [
            {'valor_abono': 20000, 'estado': 'PENDIENTE'},
          ],
        },
      ]),
    ),
    'pedidos': () => Scaffold(
      appBar: const AppTopBar(),
      body: OrdersView(
        onlyMine: true,
        orders: Future.value([
          {
            'id_venta': 42,
            'total_venta': 129900,
            'fecha_venta': '2026-11-15',
            'estado': 'RECHAZADA',
          },
          {
            'id_venta': 41,
            'total_venta': 99900,
            'fecha_venta': '2026-11-13',
            'estado': 'APROBADA',
          },
        ]),
      ),
    ),
    'abono': () =>
        const PaymentSubmissionPage(id: 21, layaway: true, available: 100000),
    'configuracion': () => const SettingsPage(),
    'perfil': () =>
        Scaffold(appBar: const AppTopBar(), body: const ProfileView()),
    'producto': () => ProductDetailPage(product: products[0]),
    'carrito': () => const CartPage(),
  };
  for (final entry in cases.entries) {
    testWidgets('Revisión visual ${entry.key}', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final photo = File('test/fixtures/catalog.jpg');
      await tester.pumpWidget(
        MaterialApp(theme: modaPlusTheme(), home: const SizedBox()),
      );
      await tester.runAsync(
        () => precacheImage(
          const AssetImage('assets/brand/isotipo.png'),
          tester.element(find.byType(SizedBox).first),
        ),
      );
      if (['catalogo', 'producto', 'abono', 'carrito'].contains(entry.key)) {
        if (entry.key != 'abono')
          debugNetworkImageHttpClientProvider = () =>
              _Images(photo.readAsBytesSync());
        addTearDown(() {
          debugNetworkImageHttpClientProvider = null;
        });
        await tester.pumpWidget(
          MaterialApp(theme: modaPlusTheme(), home: const SizedBox()),
        );
        final ImageProvider image = entry.key == 'abono'
            ? const AssetImage('assets/images/qr-pago.png')
            : const NetworkImage(imageUrl);
        await tester.runAsync(
          () =>
              precacheImage(image, tester.element(find.byType(SizedBox).first)),
        );
      }
      if (entry.key == 'perfil') {
        AppStore.instance.startSession(
          name: 'María González',
          email: 'cliente@example.com',
          phone: '3001234567',
          address: 'San Cristóbal',
          role: UserRole.client,
        );
        addTearDown(AppStore.instance.endSession);
      }
      if (entry.key == 'carrito') {
        AppStore.instance.clearCart();
        AppStore.instance.addToCart(
          CartItem(
            product: products[0],
            size: 'M',
            color: products[0].colors.first,
            quantity: 1,
          ),
        );
        addTearDown(AppStore.instance.clearCart);
      }
      final boundary = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: modaPlusTheme(),
            home: entry.value(),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      if (entry.key == 'registro') {
        await tester.tap(find.text('Crear cuenta').first);
        await tester.pumpAndSettle();
        final labels = [
          'Tipo de documento',
          'Número de documento',
          'Nombre',
          'Apellido',
          'Teléfono',
          'Correo electrónico',
          'Dirección',
          'Contraseña',
          'Confirmar contraseña',
        ];
        double previous = -1;
        for (final label in labels) {
          final y = tester.getTopLeft(find.text(label)).dy;
          expect(y, greaterThan(previous));
          previous = y;
        }
      }
      expect(tester.takeException(), isNull);
      await tester.runAsync(() async {
        final render =
            boundary.currentContext!.findRenderObject()
                as RenderRepaintBoundary;
        final image = await render.toImage(pixelRatio: 2);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        final dir = Directory('output/ui')..createSync(recursive: true);
        File('${dir.path}/${entry.key}.png')
            .writeAsBytesSync(data!.buffer.asUint8List());
        image.dispose();
      });
      debugNetworkImageHttpClientProvider = null;
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
