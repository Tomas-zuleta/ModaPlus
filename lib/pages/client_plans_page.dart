import 'package:flutter/material.dart';

import '../widgets/paginated_records.dart';

import '../services/supabase_data_service.dart';
import '../utils/format.dart';
import 'payment_submission_page.dart';
import '../widgets/app_refresh.dart';

class ClientPlansPage extends StatefulWidget {
  final Future<List<Map<String, dynamic>>>? plans;
  final Future<List<Map<String, dynamic>>> Function()? loadPlans;
  const ClientPlansPage({super.key, this.plans, this.loadPlans});
  @override
  State<ClientPlansPage> createState() => _ClientPlansPageState();
}

class _ClientPlansPageState extends State<ClientPlansPage> {
  late Future<List<Map<String, dynamic>>> _plans;
  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _plans =
        widget.loadPlans?.call() ??
        widget.plans ??
        SupabaseDataService.instance.myPlans();
  }

  Future<void> _refreshData() async {
    setState(_reload);
    await _plans;
  }

  List<Map> _rows(dynamic v) => v is List ? v.whereType<Map>().toList() : [];
  num _number(dynamic v) => num.tryParse('$v') ?? 0;
  Future<void> _pay(Map<String, dynamic> plan, int available) async {
    final sent = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentSubmissionPage(
          id: (plan['id_plan_separe'] as num).toInt(),
          layaway: true,
          available: available,
        ),
      ),
    );
    if (sent == true && mounted) {
      setState(_reload);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Abono enviado. Te avisaremos cuando sea revisado.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Mis reservas'),
      actions: [
        IconButton(
          tooltip: 'Actualizar reservas',
          onPressed: () => setState(_reload),
          icon: const Icon(Icons.refresh_rounded),
        ),
      ],
    ),
    body: FutureBuilder<List<Map<String, dynamic>>>(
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
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off_outlined, size: 48),
                    const SizedBox(height: 16),
                    const Text(
                      'No pudimos cargar tus reservas.',
                      textAlign: TextAlign.center,
                    ),
                    TextButton(
                      onPressed: () => setState(_reload),
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        final plans = snapshot.data ?? [];
        return AppRefresh(
          onRefresh: () async {
            setState(_reload);
            await _plans;
          },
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.bookmark_outline,
                      color: Color(0xFF286446),
                      size: 30,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Tu prenda, cada vez más cerca.',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Consulta lo que has abonado y envía nuevos pagos sin ir a la tienda.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              if (plans.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('Aún no tienes reservas registradas.'),
                ),
              PaginatedRecords<Map<String, dynamic>>(
                items: plans,
                itemBuilder: (context, plan) => Builder(
                  builder: (context) {
                    final total = _rows(plan['detalles_plan_separe']).fold<num>(
                      0,
                      (s, d) =>
                          s +
                          _number(d['cantidad']) *
                              _number(d['precio_unitario']),
                    );
                    final paid = _rows(plan['abonos_separe'])
                        .where((a) => a['estado'] == 'ACTIVO')
                        .fold<num>(0, (s, a) => s + _number(a['valor_abono']));
                    final requests = _rows(plan['solicitudes_abono_online'])
                      ..sort(
                        (a, b) => '${b['fecha_solicitud']}'.compareTo(
                          '${a['fecha_solicitud']}',
                        ),
                      );
                    final pending = requests
                        .where((r) => r['estado'] == 'PENDIENTE')
                        .fold<num>(0, (s, r) => s + _number(r['valor_abono']));
                    final available = (total - paid - pending)
                        .clamp(0, total)
                        .round();
                    final today = DateTime.now().toUtc().subtract(
                      const Duration(hours: 5),
                    );
                    final expires = DateTime.tryParse(
                      '${plan['fecha_vencimiento']}',
                    );
                    final validDate =
                        expires != null &&
                        !expires.isBefore(
                          DateTime(today.year, today.month, today.day),
                        );
                    final canPay =
                        plan['estado'] == 'ACTIVO' &&
                        available > 0 &&
                        validDate;
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Reserva #${plan['id_plan_separe']}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEDF3F0),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '${plan['estado']}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Vence el ${plan['fecha_vencimiento']}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 20),
                            Text(
                              formatCop(paid.round()),
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            Text(
                              'abonados de ${formatCop(total.round())}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 14),
                            LinearProgressIndicator(
                              value: total > 0
                                  ? (paid / total).clamp(0, 1).toDouble()
                                  : 0,
                              minHeight: 8,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Saldo disponible para abonar: ${formatCop(available)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            if (pending > 0)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  '${formatCop(pending.round())} en revisión',
                                  style: const TextStyle(
                                    color: Color(0xFF9A6700),
                                  ),
                                ),
                              ),
                            if (canPay)
                              Padding(
                                padding: const EdgeInsets.only(top: 18),
                                child: FilledButton.icon(
                                  onPressed: () => _pay(plan, available),
                                  icon: const Icon(Icons.add_rounded),
                                  label: const Text('Hacer un abono'),
                                ),
                              ),
                            if (!canPay && plan['estado'] == 'ACTIVO')
                              Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: Text(
                                  !validDate
                                      ? 'La fecha para abonar ha vencido. Contacta a la tienda.'
                                      : 'No hay saldo disponible para nuevos abonos.',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                            if (requests.isNotEmpty) ...[
                              const Divider(height: 32),
                              const Text(
                                'Tus comprobantes',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              for (final request in requests)
                                Padding(
                                  padding: const EdgeInsets.only(top: 14),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              formatCop(
                                                _number(request['valor_abono'])
                                                    .round(),
                                              ),
                                            ),
                                          ),
                                          Text(
                                            '${request['estado']}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (request['motivo_rechazo'] != null)
                                        Text(
                                          '${request['motivo_rechazo']}',
                                          style: const TextStyle(
                                            color: Color(0xFFB42318),
                                            fontSize: 13,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}
