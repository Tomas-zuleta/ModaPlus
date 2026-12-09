import 'package:flutter/material.dart';

import '../services/auth_session_controller.dart';
import '../services/supabase_auth_service.dart';
import '../utils/app_colors.dart';
import '../utils/fade_route.dart';
import '../widgets/brand_title.dart';
import '../widgets/login_form.dart';
import '../widgets/register_form.dart';
import 'forgot_password_page.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool _isLogin = true;
  bool _isLoading = false;
  void _toggleMode() {
    if (!_isLoading) setState(() => _isLogin = !_isLogin);
  }

  void _openForgot() => Navigator.of(context).push(
    fadeRoute(
      const ForgotPasswordPage(),
      duration: const Duration(milliseconds: 400),
    ),
  );

  Future<void> _login(String email, String password) async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    try {
      await AuthSessionController.instance.signIn(email, password);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is AuthException ? error.message : 'No se pudo iniciar sesión. Revisa tu conexión e inténtalo de nuevo.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _register(
    CustomerRegistration customer,
    String email,
    String password,
  ) async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    try {
      final active = await AuthSessionController.instance.register(
        email,
        password,
        customer,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            active ? 'Cuenta creada. Bienvenido a Moda Plus.' : 'Cuenta creada. Confirma el enlace enviado a tu correo antes de ingresar.',
          ),
        ),
      );
      setState(() => _isLogin = true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e is AuthException
                ? e.message
                : 'No se pudo completar el registro.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const BrandTitle(),
                const SizedBox(height: 28),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDF3F0),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.checkroom_outlined,
                            size: 18,
                            color: AppColors.primary,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'MODA PARA TU DÍA A DÍA',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.1,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _isLogin
                            ? 'Tu estilo.\nTu espacio.'
                            : 'Vístete a\ntu manera.',
                        style: const TextStyle(
                          fontFamily: 'ArchivoBlack',
                          fontSize: 36,
                          height: 1.05,
                          letterSpacing: -1.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _isLogin
                            ? 'Tus prendas, pedidos y reservas. Todo en un lugar.'
                            : 'Crea tu cuenta y encuentra tu próximo favorito.',
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: Color(0xFF526174),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: true, label: Text('Iniciar sesión')),
                      ButtonSegment(value: false, label: Text('Crear cuenta')),
                    ],
                    selected: {_isLogin},
                    showSelectedIcon: false,
                    onSelectionChanged: _isLoading
                        ? null
                        : (value) => setState(() => _isLogin = value.first),
                    style: SegmentedButton.styleFrom(
                      selectedBackgroundColor: AppColors.textDark,
                      selectedForegroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                if (_isLogin)
                  LoginForm(
                    isLoading: _isLoading,
                    onSubmit: _login,
                    onForgot: _openForgot,
                  )
                else
                  RegisterForm(isLoading: _isLoading, onSubmit: _register),
                const SizedBox(height: 20),
                Center(
                  child: TextButton(
                    onPressed: _isLoading ? null : _toggleMode,
                    child: Text(
                      _isLogin
                          ? '¿Primera vez? Crea tu cuenta'
                          : 'Ya tengo una cuenta',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
