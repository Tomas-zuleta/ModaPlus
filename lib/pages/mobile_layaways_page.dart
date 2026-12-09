import 'package:flutter/material.dart';

import '../widgets/paginated_records.dart';

import '../services/supabase_data_service.dart';
import '../services/administrative_transactions.dart';
import '../services/admin_permissions.dart';
import '../utils/format.dart';
import '../widgets/app_refresh.dart';
import '../widgets/admin_create_button.dart';

num _number(dynamic value) => num.tryParse('$value') ?? 0;
List<Map<String, dynamic>> _rows(dynamic value) => value is List
    ? value.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
    : [];
Map _one(dynamic value) => value is Map
    ? value
    : value is List && value.isNotEmpty && value.first is Map
    ? value.first as Map
    : {};

class MobileLayawaysPage extends StatefulWidget {
  const MobileLayawaysPage({super.key});
  @override
  State<MobileLayawaysPage> createState() => _MobileLayawaysPageState();
}

class _MobileLayawaysPageState extends State<MobileLayawaysPage> {
  late Future<List<Map<String, dynamic>>> _plans;
  String? _status;
  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _plans = SupabaseDataService.instance.layawaysForAdmin();
  }

  Future<void> _refreshData() async {
    setState(_reload);
    await _plans;
  }

  @override
  Widget build(
    BuildContext context,
  ) => FutureBuilder<List<Map<String, dynamic>>>(
    future: _plans,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done &&
          !snapshot.hasData) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError) {
        return RefreshableState(
          onRefresh: _refreshData,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'No pudimos consultar las reservas. Revisa conexión y permisos.',
                ),
                TextButton(
                  onPressed: () => setState(_reload),
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        );
      }
      final plans = snapshot.data ?? [];
      final states = plans.map((p) => '${p['estado']}').toSet().toList()
        ..sort();
      return AppRefresh(
        onRefresh: () async {
          setState(_reload);
          await _plans;
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'Plan Separe',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            const Text('Consulta reservas, productos, abonos y saldos.'),
            AdminCreateButton(
              module: 'separe',
              label: 'Crear plan separe',
              onSaved: _refreshData,
            ),
            const SizedBox(height: 20),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final state in <String?>[null, ...states])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(state ?? 'Todos'),
                        selected: _status == state,
                        onSelected: (_) => setState(() => _status = state),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (plans.isEmpty)
              const Text('Todavía no hay reservas para mostrar.'),
            PaginatedRecords<Map<String, dynamic>>(
              key: ValueKey(_status),
              items: plans
                  .where((p) => _status == null || p['estado'] == _status)
                  .toList(),
              itemBuilder: (context, plan) => Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: const Icon(Icons.bookmark_outline),
                  title: Text('Reserva #${plan['id_plan_separe']}'),
                  subtitle: Text(
                    '${_one(plan['clientes'])['nombres'] ?? ''} '
                    '${_one(plan['clientes'])['apellidos'] ?? ''}\n'
                    '${plan['estado']} · Vence ${plan['fecha_vencimiento']}',
                  ),
                  isThreeLine: true,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => _LayawayDetail(plan: plan),
                      ),
                    );
                    if (mounted) setState(_reload);
                  },
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _LayawayDetail extends StatefulWidget {
  final Map<String, dynamic> plan;
  const _LayawayDetail({required this.plan});
  @override
  State<_LayawayDetail> createState() => _LayawayDetailState();
}

class _LayawayDetailState extends State<_LayawayDetail> {
  bool _busy = false;
  late final _canAnnul = AdminPermissions.instance.can('separe', 'annul');
  Future<void> _annul() async {
    if (_busy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Anular esta reserva?'),
        content: const Text(
          'Se liberarán las prendas. Se aplicará la regla '
          'del 50 % sobre los abonos para asignar el saldo al cliente o a la tienda.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Conservar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Anular reserva'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await AdministrativeTransactions.instance.annulLayaway(
        (widget.plan['id_plan_separe'] as num).toInt(),
      );
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No se pudo anular. Actualiza la reserva y revisa tus permisos.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.plan;
    final lines = _rows(p['detalles_plan_separe']);
    final payments = _rows(p['abonos_separe']);
    final total = lines.fold<num>(
      0,
      (s, l) => s + _number(l['cantidad']) * _number(l['precio_unitario']),
    );
    final paid = payments
        .where((a) => a['estado'] == 'ACTIVO')
        .fold<num>(0, (s, a) => s + _number(a['valor_abono']));
    return Scaffold(
      appBar: AppBar(title: Text('Reserva #${p['id_plan_separe']}')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            '${p['estado']}',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          Text(
            'Inicio: ${p['fecha_inicio']} · Vence: ${p['fecha_vencimiento']}',
          ),
          const SizedBox(height: 20),
          Card(
            child: Column(
              children: [
                ListTile(
                  title: const Text('Valor reservado'),
                  trailing: Text(formatCop(total.round())),
                ),
                ListTile(
                  title: const Text('Abonado'),
                  trailing: Text(formatCop(paid.round())),
                ),
                ListTile(
                  title: const Text('Saldo pendiente'),
                  trailing: Text(
                    formatCop((total - paid).clamp(0, total).round()),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Prendas reservadas',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          for (final line in lines)
            Builder(
              builder: (context) {
                final variant = _one(line['variantes_producto']);
                return ListTile(
                  title: Text(
                    '${_one(variant['productos'])['nombre_producto'] ?? 'Prenda'}',
                  ),
                  subtitle: Text(
                    '${_one(variant['tallas'])['nombre_talla'] ?? ''} / '
                    '${_one(variant['colores'])['nombre_color'] ?? ''} · ${line['cantidad']} unidades',
                  ),
                  trailing: Text(
                    formatCop(
                      (_number(line['cantidad']) *
                              _number(line['precio_unitario']))
                          .round(),
                    ),
                  ),
                );
              },
            ),
          const Divider(height: 32),
          Text(
            'Historial de abonos',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          if (payments.isEmpty) const Text('Sin abonos registrados.'),
          for (final payment in payments)
            ListTile(
              title: Text(formatCop(_number(payment['valor_abono']).round())),
              subtitle: Text(
                '${payment['fecha_abono']} · ${payment['estado']}',
              ),
            ),
          if (p['destino_abonos'] != null)
            Text('Destino de abonos: ${p['destino_abonos']}'),
          if (!['CANCELADO', 'FINALIZADO'].contains(p['estado']))
            FutureBuilder<bool>(
              future: _canAnnul,
              builder: (context, snapshot) => snapshot.data == true
                  ? OutlinedButton.icon(
                      onPressed: _busy ? null : _annul,
                      icon: const Icon(Icons.cancel_outlined),
                      label: Text(_busy ? 'Anulando…' : 'Anular reserva'),
                    )
                  : const SizedBox.shrink(),
            ),
        ],
      ),
    );
  }
}
