/// Agregaciones de las ventas aprobadas/completadas; los pedidos pendientes
/// y rechazados no son ingresos ni unidades vendidas.
class MobileMetrics {
  final List<Map<String, dynamic>> sales, products, plans;
  MobileMetrics(this.sales, this.products, this.plans);
  static num number(dynamic v) => num.tryParse('$v') ?? 0;
  static List<Map> rows(dynamic v) =>
      v is List ? v.whereType<Map>().toList() : [];
  static DateTime businessDate(DateTime value) =>
      value.toUtc().subtract(const Duration(hours: 5));

  List<Map<String, dynamic>> inPeriod(int year, [int? month, int? day]) =>
      sales.where((s) {
        if (!['APROBADA', 'COMPLETADA'].contains(s['estado'])) return false;
        final parsed = DateTime.tryParse('${s['fecha_venta']}');
        if (parsed == null) return false;
        final d = businessDate(parsed);
        return d.year == year &&
            (month == null || d.month == month) &&
            (day == null || d.day == day);
      }).toList();

  num amount(Iterable<Map<String, dynamic>> values) =>
      values.fold<num>(0, (sum, s) => sum + number(s['total_venta']));

  List<({String name, int units})> ranking(
    int year,
    int? month, {
    required bool descending,
  }) {
    final units = <int, int>{};
    for (final sale in inPeriod(year, month)) {
      for (final line in rows(sale['detalles_venta'])) {
        final id = number(line['id_variante']).toInt();
        units[id] = (units[id] ?? 0) + number(line['cantidad']).toInt();
      }
    }
    final ranked = <({String name, int units})>[];
    for (final product in products.where((p) => p['estado'] == 'ACTIVO')) {
      final count = rows(product['variantes_producto']).fold<int>(
        0,
        (sum, v) => sum + (units[number(v['id_variante']).toInt()] ?? 0),
      );
      ranked.add((name: '${product['nombre_producto']}', units: count));
    }
    ranked.sort((a, b) {
      final order = descending
          ? b.units.compareTo(a.units)
          : a.units.compareTo(b.units);
      return order == 0 ? a.name.compareTo(b.name) : order;
    });
    return ranked.take(10).toList();
  }

  List<Map<String, dynamic>> get activePlans => plans
      .where((p) => ['ACTIVO', 'ACTIVA', 'VIGENTE'].contains(p['estado']))
      .toList();
  num get reserved => activePlans.fold<num>(
    0,
    (sum, p) =>
        sum +
        rows(p['detalles_plan_separe']).fold<num>(
          0,
          (s, d) => s + number(d['cantidad']) * number(d['precio_unitario']),
        ),
  );
  num get paid => activePlans.fold<num>(
    0,
    (sum, p) =>
        sum +
        rows(p['abonos_separe'])
            .where((a) => a['estado'] == 'ACTIVO')
            .fold<num>(0, (s, a) => s + number(a['valor_abono'])),
  );
}
