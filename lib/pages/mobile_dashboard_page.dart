import 'package:flutter/material.dart';

import '../models/mobile_metrics.dart';
import '../services/supabase_data_service.dart';
import '../utils/format.dart';
import '../widgets/app_refresh.dart';

class MobileDashboardPage extends StatefulWidget {
  const MobileDashboardPage({super.key});
  @override
  State<MobileDashboardPage> createState() => _MobileDashboardPageState();
}

class _MobileDashboardPageState extends State<MobileDashboardPage> {
  late Future<MobileMetrics> _data;
  late int _year;
  int? _month;
  final _months = const [
    'Ene',
    'Feb',
    'Mar',
    'Abr',
    'May',
    'Jun',
    'Jul',
    'Ago',
    'Sep',
    'Oct',
    'Nov',
    'Dic',
  ];
  @override
  void initState() {
    super.initState();
    final now = MobileMetrics.businessDate(DateTime.now());
    _year = now.year;
    _month = now.month;
    _reload();
  }

  void _reload() {
    _data = _load();
  }

  Future<void> _refreshData() async {
    setState(_reload);
    await _data;
  }

  Future<MobileMetrics> _load() async {
    final s = SupabaseDataService.instance;
    final sales = await s.metricSales();
    final other = await Future.wait([s.metricProducts(), s.metricPlans()]);
    return MobileMetrics(sales, other[0], other[1]);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<MobileMetrics>(
    future: _data,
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
                  const Text(
                    'No pudimos cargar los indicadores. Revisa conexión y permisos.',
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
      final data = snapshot.data!;
      final now = MobileMetrics.businessDate(DateTime.now());
      final years = {
        now.year,
        _year,
        ...data.sales
            .map((s) => DateTime.tryParse('${s['fecha_venta']}'))
            .whereType<DateTime>()
            .map((d) => MobileMetrics.businessDate(d).year),
      }.toList()..sort((a, b) => b.compareTo(a));
      Widget metric(String title, String value, IconData icon) => Card(
        child: ListTile(
          leading: Icon(icon),
          title: Text(title),
          subtitle: Text(value, style: Theme.of(context).textTheme.titleLarge),
        ),
      );
      final monthly = List.generate(
        12,
        (i) => data.amount(data.inPeriod(_year, i + 1)),
      );
      final max = monthly.fold<num>(0, (a, b) => a > b ? a : b);
      return AppRefresh(
        onRefresh: () async {
          setState(_reload);
          await _data;
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'Tu negocio, al día',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            const Text('Ventas aprobadas y completadas · Valores en COP'),
            const SizedBox(height: 20),
            Wrap(
              spacing: 16,
              runSpacing: 12,
              children: [
                DropdownButton<int>(
                  value: _year,
                  items: [
                    for (final y in years)
                      DropdownMenuItem(value: y, child: Text('$y')),
                  ],
                  onChanged: (v) => setState(() => _year = v!),
                ),
                DropdownButton<int>(
                  value: _month ?? 0,
                  items: [
                    const DropdownMenuItem(
                      value: 0,
                      child: Text('Todo el año'),
                    ),
                    for (var i = 0; i < 12; i++)
                      DropdownMenuItem(value: i + 1, child: Text(_months[i])),
                  ],
                  onChanged: (v) => setState(() => _month = v == 0 ? null : v),
                ),
              ],
            ),
            metric(
              'Ventas del período',
              formatCop(data.amount(data.inPeriod(_year, _month)).round()),
              Icons.payments_outlined,
            ),
            metric(
              'Ventas de hoy',
              formatCop(
                data
                    .amount(data.inPeriod(now.year, now.month, now.day))
                    .round(),
              ),
              Icons.today_outlined,
            ),
            metric(
              'Planes activos',
              '${data.activePlans.length}',
              Icons.bookmark_outline,
            ),
            metric(
              'Monto reservado',
              formatCop(data.reserved.round()),
              Icons.checkroom_outlined,
            ),
            metric(
              'Abonado en planes activos',
              formatCop(data.paid.round()),
              Icons.account_balance_wallet_outlined,
            ),
            const SizedBox(height: 24),
            Text(
              'Ventas mensuales · $_year',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < 12; i++)
              Semantics(
                label: '${_months[i]}: ${formatCop(monthly[i].round())}',
                excludeSemantics: true,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      SizedBox(width: 36, child: Text(_months[i])),
                      Expanded(
                        child: LinearProgressIndicator(
                          value: max > 0 ? (monthly[i] / max).toDouble() : 0,
                          minHeight: 10,
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 105,
                        child: Text(
                          formatCop(monthly[i].round()),
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 20),
            for (final descending in [true, false]) ...[
              Text(
                descending ? 'Top 10 más vendidos' : 'Top 10 menos vendidos',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const Text('Unidades por producto en el período seleccionado'),
              if (data.products.isEmpty)
                const Text('Sin productos para mostrar.'),
              for (final product in data.ranking(
                _year,
                _month,
                descending: descending,
              ))
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(product.name),
                  trailing: Text('${product.units} uds.'),
                ),
              const SizedBox(height: 24),
            ],
          ],
        ),
      );
    },
  );
}
