import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:modaplus/widgets/creation_form_layout.dart';

void main() {
  testWidgets(
    'save stays reachable on narrow screen with large text and keyboard',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var saved = false;
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 640),
              textScaler: TextScaler.linear(1.6),
              disableAnimations: true,
              viewInsets: EdgeInsets.only(bottom: 220),
            ),
            child: Scaffold(
              body: CreationFormLayout(
                title: 'Crear producto',
                description: 'Completa los datos del producto.',
                icon: Icons.inventory_2_outlined,
                action: FilledButton(
                  onPressed: () => saved = true,
                  child: const Text('Guardar'),
                ),
                children: List.generate(
                  12,
                  (i) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: TextFormField(
                      decoration: InputDecoration(labelText: 'Campo $i'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Guardar'));
      expect(saved, isTrue);
      final before = tester.getTopLeft(find.text('Guardar'));
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -700),
      );
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Guardar')), before);
      expect(tester.takeException(), isNull);
    },
  );
}
