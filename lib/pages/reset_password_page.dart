import 'package:flutter/material.dart';

import '../services/auth_session_controller.dart';
import '../services/supabase_auth_service.dart';
import '../utils/validators.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/primary_button.dart';

class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key});
  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    try {
      await AuthSessionController.instance.finishRecovery(_password.text);
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Contraseña actualizada. Inicia sesión con tu nueva contraseña.',
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(
          () => _error = e is AuthException ? e.message : 'No se pudo actualizar la contraseña. Revisa tu conexión y reintenta.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Nueva contraseña')),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: AutofillGroup(
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.lock_reset_rounded, size: 56),
                    const SizedBox(height: 20),
                    Text(
                      'Recupera tu acceso',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Elige una contraseña nueva de al menos 8 caracteres.',
                    ),
                    const SizedBox(height: 28),
                    AuthTextField(
                      label: 'Nueva contraseña',
                      controller: _password,
                      isPassword: true,
                      validator: Validators.password,
                      autofillHints: const [AutofillHints.newPassword],
                    ),
                    const SizedBox(height: 20),
                    AuthTextField(
                      label: 'Confirmar contraseña',
                      controller: _confirmation,
                      isPassword: true,
                      textInputAction: TextInputAction.done,
                      validator: Validators.confirmPassword(
                        () => _password.text,
                      ),
                      onFieldSubmitted: (_) => _save(),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 16),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          _error!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    PrimaryButton(
                      text: 'Guardar contraseña',
                      isLoading: _saving,
                      onPressed: _save,
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: _saving
                          ? null
                          : AuthSessionController.instance.signOut,
                      child: const Text('Cancelar y volver al acceso'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
