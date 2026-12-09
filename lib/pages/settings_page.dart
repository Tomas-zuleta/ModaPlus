import 'package:flutter/material.dart';

import '../services/app_preferences.dart';
import 'legal_draft_page.dart';
import 'project_policies_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final prefs = AppPreferences.instance;
    return ListenableBuilder(
      listenable: prefs,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: const Text('Configuración')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'A tu gusto.',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            const Text('Pequeños ajustes para sentirte en casa.'),
            const SizedBox(height: 28),
            Text(
              'Tu experiencia',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 8,
                    ),
                    title: const Text('Animaciones'),
                    subtitle: const Text('Movimientos suaves al navegar'),
                    value: prefs.animations,
                    onChanged: prefs.setAnimations,
                  ),
                  const Divider(height: 1, indent: 18, endIndent: 18),
                  SwitchListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 8,
                    ),
                    title: const Text('Confirmar al quitar una prenda'),
                    subtitle: const Text(
                      'Pedir confirmación al vaciar el carrito',
                    ),
                    value: prefs.confirmRemove,
                    onChanged: prefs.setConfirmRemove,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Nuestra tienda',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            const Card(
              child: ListTile(
                contentPadding: EdgeInsets.all(18),
                leading: Icon(Icons.storefront_outlined),
                title: Text('ModaPlus'),
                subtitle: Text('Parque principal de San Cristóbal'),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Para comprar con tranquilidad',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  ListTile(
                    contentPadding: const EdgeInsets.all(18),
                    leading: const Icon(Icons.rule_outlined),
                    title: const Text('Pedidos y Plan Separe'),
                    subtitle: const Text('Plazos, abonos y condiciones'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ProjectPoliciesPage(),
                      ),
                    ),
                  ),
                  const Divider(height: 1, indent: 18, endIndent: 18),
                  ListTile(
                    contentPadding: const EdgeInsets.all(18),
                    leading: const Icon(Icons.description_outlined),
                    title: const Text('Términos y condiciones'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const LegalDraftPage()),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            const Center(
              child: Text(
                'ModaPlus · Viste tu historia',
                style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
