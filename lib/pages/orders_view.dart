import 'package:flutter/material.dart';

import '../widgets/paginated_records.dart';

import '../services/supabase_data_service.dart';
import '../utils/format.dart';
import '../utils/app_colors.dart';
import 'sale_review_page.dart';
import '../widgets/app_refresh.dart';
import '../widgets/order_pickup_notice.dart';
import '../widgets/admin_create_button.dart';

class OrdersView extends StatefulWidget {
  final bool onlyMine;
  final Future<List<Map<String, dynamic>>>? orders;
  final Future<List<Map<String, dynamic>>> Function()? loadOrders;
  const OrdersView({
    super.key,
    this.onlyMine = false,
    this.orders,
    this.loadOrders,
  });
  @override
  State<OrdersView> createState() => _OrdersViewState();
}

class _OrdersViewState extends State<OrdersView> {
  late Future<List<Map<String, dynamic>>> _orders;
  String? _status;
  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _orders =
        widget.loadOrders?.call() ??
        widget.orders ??
        (widget.onlyMine
            ? SupabaseDataService.instance.myOrders()
            : SupabaseDataService.instance.recentSalesForAdmin());
  }

  Future<void> _refreshData() async {
    setState(_reload);
    await _orders;
  }

  String _clientLabel(Map<String, dynamic> order) {
    final client = order['clientes'] as Map?;
    final name = [client?['nombres'], client?['apellidos']]
        .whereType<String>()
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .join(' ');
    return name.isEmpty ? 'Cliente sin nombre registrado' : 'Cliente: $name';
  }

  String _state(String value) => switch (value) {
    'PENDIENTE' => 'En revisión',
    'RECHAZADA' => 'Comprobante rechazado',
    'APROBADA' => 'Listo para recoger',
    'COMPLETADA' => 'Completado',
    'ANULADA' => 'Anulado',
    _ => value,
  };

  Color _stateColor(String value) => switch (value) {
    'PENDIENTE' => const Color(0xFFF59E0B),
    'RECHAZADA' => const Color(0xFFEF4444),
    'APROBADA' => const Color(0xFF10B981),
    'COMPLETADA' => const Color(0xFF059669),
    'ANULADA' => const Color(0xFF6B7280),
    _ => const Color(0xFF6B7280),
  };

  Color _stateBg(String value) => switch (value) {
    'PENDIENTE' => const Color(0xFFFBF3DB),
    'RECHAZADA' => const Color(0xFFFEE2E2),
    'APROBADA' => const Color(0xFFD1FAE5),
    'COMPLETADA' => const Color(0xFFCCFBF1),
    'ANULADA' => const Color(0xFFF3F4F6),
    _ => const Color(0xFFF3F4F6),
  };

  @override
  Widget build(
    BuildContext context,
  ) => FutureBuilder<List<Map<String, dynamic>>>(
    future: _orders,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done && !snapshot.hasData) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError) {
        return RefreshableState(
          onRefresh: _refreshData,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_outlined, size: 48),
                const SizedBox(height: 16),
                const Text('No pudimos cargar los pedidos.'),
                TextButton(
                  onPressed: () => setState(_reload),
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        );
      }
      final all = snapshot.data ?? [];
      final states = all.map((o) => '${o['estado']}').toSet().toList()..sort();
      final filtered = all
          .where((o) => _status == null || o['estado'] == _status)
          .toList();
      return AppRefresh(
        onRefresh: () async {
          setState(_reload);
          await _orders;
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 4),
            Text(
              widget.onlyMine ? 'Tus pedidos.' : 'Pedidos de la tienda.',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              widget.onlyMine
                  ? 'Sigue tus compras y el estado de tus pagos.'
                  : 'Revisa los pagos y prepara las próximas entregas.',
            ),
            const SizedBox(height: 22),
            if (!widget.onlyMine)
              AdminCreateButton(
                module: 'ventas',
                label: 'Crear venta',
                onSaved: _refreshData,
              ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final state in <String?>[null, ...states])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        showCheckmark: false,
                        label: Text(state == null ? 'Todos' : _state(state)),
                        selected: _status == state,
                        onSelected: (_) => setState(() => _status = state),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (filtered.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text('Aún no hay pedidos en esta categoría.'),
              ),
            PaginatedRecords<Map<String, dynamic>>(
              key: ValueKey(_status),
              items: filtered,
              itemBuilder: (context, order) => Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () async {
                    final id = (order['id_venta'] as num?)?.toInt();
                    if (id == null) return;
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SaleReviewPage(
                          saleId: id,
                          isAdmin: !widget.onlyMine,
                        ),
                      ),
                    );
                    if (mounted) setState(_reload);
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.receipt_long_outlined,
                              size: 22,
                              color: Color(0xFF64748B),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Pedido #${order['id_venta']}',
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _stateBg('${order['estado']}'),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                _state('${order['estado']}'),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: _stateColor('${order['estado']}'),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(_clientLabel(order)),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Total',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    formatCop(
                                      (num.tryParse(
                                                '${order['total_venta']}') ??
                                          0)
                                          .round(),
                                    ),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  DateTime.tryParse(
                                            '${order['fecha_venta']}') == null
                                      ? '-'
                                      : formatDate(
                                          DateTime.parse(
                                              '${order['fecha_venta']}'),
                                        ),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        OrderPickupNotice(status: '${order['estado']}'),
                        if (order['estado'] == 'RECHAZADA')
                          const Padding(
                            padding: EdgeInsets.only(top: 10),
                            child: Text(
                              'Abre el pedido para revisar el motivo y subir un nuevo comprobante.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF526174),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}
