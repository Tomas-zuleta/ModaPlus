import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../models/user_role.dart';
import '../utils/app_colors.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/primary_button.dart';
import '../services/auth_session_controller.dart';
import '../services/supabase_auth_service.dart';
import 'settings_page.dart';
import 'client_plans_page.dart';
import 'orders_view.dart';
import '../widgets/app_refresh.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final _formKey = GlobalKey<FormState>();
  final _addressCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  bool _editing = false;
  bool _saving = false;
  bool _signingOut = false;

  Future<void> _refreshProfile() async {
    final account = await SupabaseAuthService.instance.currentAccount();
    if (!mounted) return;
    AppStore.instance.updateProfile(
      name: account.name,
      phone: account.phone,
      address: account.address,
      email: account.email,
    );
  }

  @override
  void dispose() {
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  void _startEdit() {
    final s = AppStore.instance.session;
    _addressCtrl.text = s?.address ?? '';
    _phoneCtrl.text = s?.phone ?? '';
    setState(() => _editing = true);
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final account = await SupabaseAuthService.instance.updateProfile(
        phone: _phoneCtrl.text,
        address: _addressCtrl.text,
      );
      if (!mounted) return;
      AppStore.instance.updateProfile(
        name: account.name,
        phone: account.phone,
        address: account.address,
      );
      setState(() => _editing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Datos de contacto guardados')),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e is AuthException
                  ? e.message
                  : 'No se pudieron guardar los cambios.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _logout() async {
    if (_signingOut) return;
    setState(() => _signingOut = true);
    try {
      await AuthSessionController.instance.signOut();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se pudo cerrar la sesión. Inténtalo de nuevo.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _signingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: AppStore.instance,
    builder: (context, _) {
      final s = AppStore.instance.session;
      if (s == null) return const SizedBox.shrink();
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: AppRefresh(
            onRefresh: _refreshProfile,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDF3F0),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: const Color(0xFFD2E8DC),
                        child: Text(
                          _initials(s.name),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF286446),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.role == UserRole.admin
                                  ? 'TU ESPACIO DE TRABAJO'
                                  : 'TU ESPACIO MODAPLUS',
                              style: const TextStyle(
                                fontSize: 10,
                                letterSpacing: 1,
                                color: Color(0xFF286446),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              s.name,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              s.role == UserRole.admin
                                  ? 'Administrador'
                                  : 'Cliente',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Tus datos',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    if (!_editing)
                      TextButton(
                        onPressed: _startEdit,
                        child: const Text('Editar contacto'),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Nombre',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                        Text(
                          s.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Correo de acceso',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                        Text(s.email, style: const TextStyle(fontSize: 15)),
                        const Divider(height: 32),
                        if (_editing)
                          Form(
                            key: _formKey,
                            child: Column(
                              children: [
                                AuthTextField(
                                  label: 'Teléfono',
                                  controller: _phoneCtrl,
                                  keyboardType: TextInputType.phone,
                                  validator: (v) =>
                                      RegExp(r'^\+?[0-9\s]{7,15}$')
                                          .hasMatch((v ?? '').trim())
                                      ? null
                                      : 'Ingresa un teléfono válido',
                                ),
                                const SizedBox(height: 18),
                                AuthTextField(
                                  label: 'Dirección',
                                  controller: _addressCtrl,
                                ),
                                const SizedBox(height: 22),
                                PrimaryButton(
                                  text: 'Guardar cambios',
                                  isLoading: _saving,
                                  onPressed: _save,
                                ),
                                TextButton(
                                  onPressed: _saving
                                      ? null
                                      : () => setState(() => _editing = false),
                                  child: const Text('Cancelar'),
                                ),
                              ],
                            ),
                          )
                        else ...[
                          const Text(
                            'Teléfono',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                          Text(s.phone.isEmpty ? 'Sin registrar' : s.phone),
                          const SizedBox(height: 18),
                          const Text(
                            'Dirección',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                          Text(s.address.isEmpty ? 'Sin registrar' : s.address),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (s.role == UserRole.client) ...[
                  Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: const Icon(
                        Icons.shopping_bag_outlined,
                        color: AppColors.primary,
                      ),
                      title: const Text('Mis pedidos'),
                      subtitle: const Text('Compras y comprobantes'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => Scaffold(
                            appBar: AppBar(title: const Text('Mis pedidos')),
                            body: const OrdersView(onlyMine: true),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: const Icon(
                        Icons.bookmark_outline,
                        color: AppColors.primary,
                      ),
                      title: const Text('Mis reservas'),
                      subtitle: const Text('Plan Separe y abonos'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ClientPlansPage(),
                        ),
                      ),
                    ),
                  ),
                ],
                Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: const Icon(
                      Icons.tune_outlined,
                      color: AppColors.primary,
                    ),
                    title: const Text('Configuración'),
                    subtitle: const Text('Preferencias e información'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SettingsPage()),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: _signingOut ? null : _logout,
                  icon: const Icon(Icons.logout_rounded, size: 18),
                  label: Text(
                    _signingOut ? 'Cerrando sesión…' : 'Cerrar sesión',
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      );
    },
  );
}
