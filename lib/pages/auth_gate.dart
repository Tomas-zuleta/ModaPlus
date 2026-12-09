import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../models/user_role.dart';
import '../services/auth_session_controller.dart';
import 'admin_shell.dart';
import 'client_shell.dart';
import 'auth_page.dart';
import 'reset_password_page.dart';

final appNavigatorKey = GlobalKey<NavigatorState>();

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: AuthSessionController.instance,
    builder: (context, _) {
      final auth = AuthSessionController.instance;
      return switch (auth.phase) {
        SessionPhase.loading => const Scaffold(
          body: Center(
            child: CircularProgressIndicator(
              semanticsLabel: 'Verificando tu sesión',
            ),
          ),
        ),
        SessionPhase.signedOut => const AuthPage(),
        SessionPhase.recovery => const ResetPasswordPage(),
        SessionPhase.signedIn =>
          AppStore.instance.session?.role == UserRole.admin
              ? const AdminShell()
              : const ClientShell(),
        SessionPhase.failed => Scaffold(
          body: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off_outlined, size: 48),
                    const SizedBox(height: 16),
                    Text(
                      auth.error ?? 'No pudimos verificar tu sesión.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: auth.restore,
                      child: const Text('Reintentar'),
                    ),
                    TextButton(
                      onPressed: auth.signOut,
                      child: const Text('Volver a iniciar sesión'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      };
    },
  );
}
