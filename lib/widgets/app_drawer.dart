import 'package:flutter/material.dart';

import '../services/auth_session_controller.dart';
import '../models/user_role.dart';
import '../utils/app_colors.dart';
import '../pages/orders_view.dart';
import '../pages/client_plans_page.dart';
import '../pages/profile_view.dart';
import '../pages/settings_page.dart';
import '../pages/mobile_dashboard_page.dart';
import '../pages/mobile_layaways_page.dart';
import 'brand_title.dart';

class AppDrawer extends StatelessWidget {
  final String name;
  final UserRole role;
  final ValueChanged<int>? onNavigate;
  final bool clientStyle;
  const AppDrawer({
    super.key,
    required this.name,
    required this.role,
    this.onNavigate,
    this.clientStyle = false,
  });
  @override
  Widget build(BuildContext context) {
    final admin = role == UserRole.admin;
    final items =
        <({String title, String subtitle, IconData icon, Widget page})>[
          if (admin)
            (
              title: 'Indicadores',
              subtitle: 'El pulso de tu negocio',
              icon: Icons.bar_chart_rounded,
              page: Scaffold(
                appBar: AppBar(title: const Text('Indicadores')),
                body: const MobileDashboardPage(),
              ),
            ),
          (
            title: admin ? 'Plan Separe' : 'Mis reservas',
            subtitle: 'Reservas y abonos',
            icon: Icons.bookmark_outline,
            page: admin
                ? Scaffold(
                    appBar: AppBar(title: const Text('Plan Separe')),
                    body: const MobileLayawaysPage(),
                  )
                : const ClientPlansPage(),
          ),
          (
            title: admin ? 'Pedidos' : 'Mis pedidos',
            subtitle: 'Pagos y entregas',
            icon: Icons.shopping_bag_outlined,
            page: Scaffold(
              appBar: AppBar(title: const Text('Pedidos')),
              body: OrdersView(onlyMine: !admin),
            ),
          ),
          (
            title: 'Mi perfil',
            subtitle: 'Tus datos de contacto',
            icon: Icons.person_outline,
            page: Scaffold(
              appBar: AppBar(title: const Text('Mi perfil')),
              body: const ProfileView(),
            ),
          ),
          (
            title: 'Configuración',
            subtitle: 'Tu experiencia en ModaPlus',
            icon: Icons.tune_outlined,
            page: const SettingsPage(),
          ),
        ];
    final ink = clientStyle
        ? AppColors.clientTextDark
        : AppColors.textDark;
    final muted = clientStyle
        ? AppColors.clientTextMuted
        : const Color(0xFF64748B);
    final primary = clientStyle
        ? AppColors.clientPrimaryDark
        : const Color(0xFF286446);
    final bg = clientStyle
        ? AppColors.clientBg
        : Colors.white;
    return Drawer(
      backgroundColor: bg,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 28, 24, 0),
              child: BrandTitle(),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hola,',
                    style: TextStyle(fontSize: 14, color: muted),
                  ),
                  const SizedBox(height: 4),
                  Text(name, style: Theme.of(context).textTheme.titleLarge),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 12),
                children: [
                  for (final item in items)
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 8,
                      ),
                      leading: Icon(item.icon, color: primary),
                      title: Text(item.title, style: TextStyle(color: ink)),
                      subtitle: Text(
                        item.subtitle,
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                      onTap: () {
                        final navigator = Navigator.of(context);
                        navigator.pop();
                        navigator.push(
                          MaterialPageRoute(builder: (_) => item.page),
                        );
                      },
                    ),
                ],
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: primary,
                  side: BorderSide(color: primary),
                ),
                onPressed: () async {
                  try {
                    await AuthSessionController.instance.signOut();
                  } catch (_) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'No pudimos cerrar la sesión. Intenta de nuevo.',
                          ),
                        ),
                      );
                    }
                  }
                },
                icon: const Icon(Icons.logout_rounded, size: 20),
                label: const Text('Cerrar sesión'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
