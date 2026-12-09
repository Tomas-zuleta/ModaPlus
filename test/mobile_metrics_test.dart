import 'package:flutter_test/flutter_test.dart';
import 'package:modaplus/models/mobile_metrics.dart';

void main() {
  test('Solo cuenta ventas aprobadas/completadas en fecha de Colombia', () {
    final metrics = MobileMetrics(
      [
        {
          'fecha_venta': '2026-11-01T02:00:00Z',
          'estado': 'APROBADA',
          'total_venta': 50,
        },
        {
          'fecha_venta': '2026-11-01T15:00:00Z',
          'estado': 'COMPLETADA',
          'total_venta': 100,
        },
        {
          'fecha_venta': '2026-11-01T15:00:00Z',
          'estado': 'PENDIENTE',
          'total_venta': 500,
        },
        {
          'fecha_venta': '2026-11-01T15:00:00Z',
          'estado': 'RECHAZADA',
          'total_venta': 900,
        },
      ],
      [],
      [],
    );
    expect(metrics.amount(metrics.inPeriod(2026, 10)), 50);
    expect(metrics.amount(metrics.inPeriod(2026, 11, 1)), 100);
    expect(metrics.amount(metrics.inPeriod(2026)), 150);
  });

  test(
    'Agrupa variantes por producto e incluye cero ventas en menos vendidos',
    () {
      final metrics = MobileMetrics(
        [
          {
            'fecha_venta': '2026-11-12T16:00:00Z',
            'estado': 'APROBADA',
            'detalles_venta': [
              {'id_variante': 1, 'cantidad': 2},
              {'id_variante': 2, 'cantidad': 3},
            ],
          },
        ],
        [
          {
            'nombre_producto': 'Chaqueta',
            'estado': 'ACTIVO',
            'variantes_producto': [
              {'id_variante': 1},
              {'id_variante': 2},
            ],
          },
          {
            'nombre_producto': 'Camisa',
            'estado': 'ACTIVO',
            'variantes_producto': [
              {'id_variante': 3},
            ],
          },
        ],
        [],
      );
      expect(metrics.ranking(2026, 11, descending: true).first.units, 5);
      expect(metrics.ranking(2026, 11, descending: false).first.name, 'Camisa');
    },
  );

  test('Excluye reservas canceladas y abonos anulados de los indicadores', () {
    final metrics = MobileMetrics([], [], [
      {
        'estado': 'ACTIVO',
        'detalles_plan_separe': [
          {'cantidad': 2, 'precio_unitario': 100},
        ],
        'abonos_separe': [
          {'estado': 'ACTIVO', 'valor_abono': 50},
          {'estado': 'ANULADO', 'valor_abono': 80},
        ],
      },
      {
        'estado': 'CANCELADO',
        'detalles_plan_separe': [
          {'cantidad': 1, 'precio_unitario': 999},
        ],
        'abonos_separe': [
          {'estado': 'ACTIVO', 'valor_abono': 999},
        ],
      },
    ]);
    expect(metrics.activePlans.length, 1);
    expect(metrics.reserved, 200);
    expect(metrics.paid, 50);
  });
}
