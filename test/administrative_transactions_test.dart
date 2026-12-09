import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:modaplus/services/administrative_transactions.dart';

void main() {
  for (final plan in [false, true]) {
    test(
      '${plan ? 'Plan' : 'Venta'} guarda cabecera y prendas en una sola operación del servidor',
      () async {
        final calls = <http.Request>[];
        final permissions = <String>[];
        final client = SupabaseClient(
          'https://fixture.supabase.co',
          'public-fixture',
          httpClient: MockClient((request) async {
            calls.add(request);
            return http.Response(
              '42',
              200,
              request: request,
              headers: {'content-type': 'application/json'},
            );
          }),
        );
        addTearDown(client.dispose);
        final service = AdministrativeTransactions(
          client: client,
          authorize: (module, action) async {
            permissions.add('$module.$action');
          },
        );
        final header = <String, dynamic>{
          plan ? 'id_plan_separe' : 'id_venta': 0,
          'id_cliente': 7,
          'estado': plan ? 'ACTIVO' : 'APROBADA',
        };
        final lines = <Map<String, dynamic>>[
          {'id_variante': 9, 'cantidad': 2, 'precio_unitario': 40000},
        ];
        final id = plan
            ? await service.saveLayaway(header, lines)
            : await service.saveSale(header, lines);
        expect(id, 42);
        expect(permissions, [plan ? 'separe.create' : 'ventas.create']);
        expect(calls, hasLength(1));
        expect(
          calls.single.url.path,
          '/rest/v1/rpc/${plan ? 'guardar_plan_separe' : 'guardar_venta'}',
        );
        expect(jsonDecode(calls.single.body), {
          plan ? 'p_plan' : 'p_venta': header,
          'p_detalles': lines,
        });
      },
    );
  }
  test('No envía escrituras si se deniega el permiso', () async {
    var calls = 0;
    final client = SupabaseClient(
      'https://fixture.supabase.co',
      'public-fixture',
      httpClient: MockClient((request) async {
        calls++;
        return http.Response('null', 200);
      }),
    );
    addTearDown(client.dispose);
    final service = AdministrativeTransactions(
      client: client,
      authorize: (_, _) async => throw StateError('Sin permiso'),
    );
    await expectLater(service.annulLayaway(5), throwsStateError);
    expect(calls, 0);
  });
  test('Anular reserva usa el RPC que liquida abonos y libera stock', () async {
    late http.Request call;
    final client = SupabaseClient(
      'https://fixture.supabase.co',
      'public-fixture',
      httpClient: MockClient((request) async {
        call = request;
        return http.Response(
          'null',
          200,
          request: request,
          headers: {'content-type': 'application/json'},
        );
      }),
    );
    addTearDown(client.dispose);
    final service = AdministrativeTransactions(
      client: client,
      authorize: (module, action) async {
        expect('$module.$action', 'separe.annul');
      },
    );
    await service.annulLayaway(8);
    expect(call.url.path, '/rest/v1/rpc/anular_plan_separe');
    expect(jsonDecode(call.body), {'p_id': 8});
  });
}
