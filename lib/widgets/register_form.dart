import 'package:flutter/material.dart';

import '../pages/legal_draft_page.dart';
import '../services/supabase_auth_service.dart';
import '../utils/validators.dart';
import 'auth_card.dart';
import 'auth_header.dart';
import 'auth_text_field.dart';
import 'primary_button.dart';

class RegisterForm extends StatefulWidget {
  final bool isLoading;
  final void Function(
    CustomerRegistration customer,
    String email,
    String password,
  )
  onSubmit;
  const RegisterForm({
    super.key,
    required this.isLoading,
    required this.onSubmit,
  });
  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  final _form = GlobalKey<FormState>();
  final _document = TextEditingController(),
      _name = TextEditingController(),
      _surname = TextEditingController(),
      _phone = TextEditingController(),
      _email = TextEditingController(),
      _address = TextEditingController(),
      _password = TextEditingController(),
      _confirmation = TextEditingController();
  String? _documentType;
  bool _accepted = false;
  @override
  void dispose() {
    for (final c in [
      _document,
      _name,
      _surname,
      _phone,
      _email,
      _address,
      _password,
      _confirmation,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (widget.isLoading || !_form.currentState!.validate()) return;
    if (!_accepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lee y acepta las condiciones para continuar.'),
        ),
      );
      return;
    }
    widget.onSubmit(
      CustomerRegistration(
        tipoDocumento: _documentType!,
        identificacion: _document.text.trim(),
        nombres: _name.text.trim(),
        apellidos: _surname.text.trim(),
        telefono: _phone.text.trim(),
        direccion: _address.text.trim(),
      ),
      _email.text.trim(),
      _password.text,
    );
  }

  @override
  Widget build(BuildContext context) => AuthCard(
    child: AutofillGroup(
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AuthHeader(
              title: 'Crear cuenta',
              subtitle: 'Completa tus datos para empezar.',
            ),
            const Text(
              'Tipo de documento',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 9),
            DropdownButtonFormField<String>(
              initialValue: _documentType,
              isExpanded: true,
              hint: const Text('Seleccionar'),
              items: const [
                DropdownMenuItem(
                  value: 'CC',
                  child: Text('Cédula de ciudadanía'),
                ),
                DropdownMenuItem(
                  value: 'CE',
                  child: Text('Cédula de extranjería'),
                ),
                DropdownMenuItem(value: 'PASAPORTE', child: Text('Pasaporte')),
              ],
              validator: (v) =>
                  v == null ? 'Selecciona tu tipo de documento' : null,
              onChanged: widget.isLoading
                  ? null
                  : (v) => setState(() => _documentType = v),
            ),
            const SizedBox(height: 18),
            AuthTextField(
              label: 'Número de documento',
              hint: 'Ej. 1000123456',
              controller: _document,
              validator: (v) => (v ?? '').trim().length < 5
                  ? 'Ingresa un documento válido'
                  : null,
            ),
            const SizedBox(height: 18),
            AuthTextField(
              label: 'Nombre',
              controller: _name,
              validator: Validators.name,
              autofillHints: const [AutofillHints.givenName],
            ),
            const SizedBox(height: 18),
            AuthTextField(
              label: 'Apellido',
              controller: _surname,
              validator: Validators.required('Ingresa tu apellido'),
              autofillHints: const [AutofillHints.familyName],
            ),
            const SizedBox(height: 18),
            AuthTextField(
              label: 'Teléfono',
              hint: '300 123 4567',
              controller: _phone,
              keyboardType: TextInputType.phone,
              validator: (v) =>
                  RegExp(r'^\+?[0-9\s]{7,15}$').hasMatch((v ?? '').trim())
                  ? null
                  : 'Ingresa un teléfono válido',
              autofillHints: const [AutofillHints.telephoneNumber],
            ),
            const SizedBox(height: 18),
            AuthTextField(
              label: 'Correo electrónico',
              hint: 'tu@correo.com',
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              validator: Validators.email,
              autofillHints: const [AutofillHints.email],
            ),
            const SizedBox(height: 18),
            AuthTextField(
              label: 'Dirección',
              hint: 'Calle, número y ciudad',
              controller: _address,
              validator: Validators.required('Ingresa tu dirección'),
              autofillHints: const [AutofillHints.streetAddressLine1],
            ),
            const SizedBox(height: 18),
            AuthTextField(
              label: 'Contraseña',
              hint: 'Mínimo 8 caracteres',
              controller: _password,
              isPassword: true,
              validator: Validators.password,
              autofillHints: const [AutofillHints.newPassword],
            ),
            const SizedBox(height: 18),
            AuthTextField(
              label: 'Confirmar contraseña',
              controller: _confirmation,
              isPassword: true,
              validator: Validators.confirmPassword(() => _password.text),
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LegalDraftPage()),
              ),
              icon: const Icon(Icons.description_outlined, size: 18),
              label: const Text('Leer términos y condiciones'),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _accepted,
              onChanged: widget.isLoading
                  ? null
                  : (v) => setState(() => _accepted = v ?? false),
              title: const Text(
                'He leído y acepto las condiciones',
                style: TextStyle(fontSize: 14),
              ),
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              text: 'Crear mi cuenta',
              isLoading: widget.isLoading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    ),
  );
}
