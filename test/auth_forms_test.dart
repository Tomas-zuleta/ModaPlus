import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:modaplus/pages/reset_password_page.dart';
import 'package:modaplus/pages/forgot_password_page.dart';
import 'package:modaplus/widgets/login_form.dart';

void main() {
  testWidgets('El login valida el correo antes de enviar las credenciales', (
    tester,
  ) async {
    var submitted = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: LoginForm(
              isLoading: false,
              onForgot: () {},
              onSubmit: (_, _) => submitted = true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'correo-invalido');
    await tester.enterText(find.byType(TextFormField).last, 'password');
    await tester.tap(find.text('Ingresar'));
    await tester.pumpAndSettle();
    expect(submitted, isFalse);
    expect(find.text('Correo no válido'), findsOneWidget);
  });

  testWidgets('La nueva contraseña valida longitud y confirmación', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ResetPasswordPage()));
    await tester.enterText(find.byType(TextFormField).first, 'corta');
    await tester.enterText(find.byType(TextFormField).last, 'diferente');
    await tester.ensureVisible(find.text('Guardar contraseña'));
    await tester.tap(find.text('Guardar contraseña'));
    await tester.pumpAndSettle();
    expect(find.text('Mínimo 8 caracteres'), findsOneWidget);
    expect(find.text('Las contraseñas no coinciden'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final page in [const ResetPasswordPage(), const ForgotPasswordPage()]) {
    testWidgets('${page.runtimeType} admite pantalla estrecha y texto grande', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.5)),
            child: child!,
          ),
          home: page,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
