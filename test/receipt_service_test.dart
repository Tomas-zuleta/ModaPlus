import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:modaplus/services/receipt_service.dart';

const _uid = '00000000-0000-0000-0000-000000000001';
String _token() {
  String encode(Object value) =>
      base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
  return '${encode({'alg': 'HS256', 'typ': 'JWT'})}.${encode({'sub': _uid, 'exp': DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600})}.fixture';
}

ReceiptFile _receipt() => ReceiptFile(
  name: 'pago.png',
  bytes: Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10]),
);

void main() {
  test('Rechaza archivos con extensión falsa y archivos mayores a 1 MB', () {
    expect(
      () => ReceiptFile(
        name: 'pago.png',
        bytes: Uint8List.fromList(utf8.encode('%PDF-fixture')),
      ),
      throwsFormatException,
    );
    expect(
      () => ReceiptFile(name: 'pago.pdf', bytes: Uint8List(1024 * 1024 + 1)),
      throwsFormatException,
    );
  });

  for (final layaway in [false, true]) {
    test(
      layaway
          ? 'El abono usa el RPC y carpeta de abonos de la web'
          : 'El reenvío conserva el pedido y usa su RPC autorizado',
      () async {
        final requests = <http.Request>[];
        final client = SupabaseClient(
          'https://fixture.supabase.co',
          'public-test-key',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
          httpClient: MockClient((request) async {
            requests.add(request);
            if (request.url.path == '/auth/v1/token')
              return http.Response(
                jsonEncode({
                  'access_token': _token(),
                  'token_type': 'bearer',
                  'refresh_token': 'fixture',
                  'expires_in': 3600,
                  'user': {
                    'id': _uid,
                    'aud': 'authenticated',
                    'email': 'fixture@example.com',
                    'created_at': '2026-01-01T00:00:00Z',
                  },
                }),
                200,
                headers: {'content-type': 'application/json'},
              );
            if (request.url.path.contains('/storage/'))
              return http.Response(
                '{"Key":"comprobantes/fixture"}',
                200,
                headers: {'content-type': 'application/json'},
              );
            return http.Response(
              layaway ? '12' : 'null',
              200,
              headers: {'content-type': 'application/json'},
              request: request,
            );
          }),
        );
        addTearDown(client.dispose);
        await client.auth.signInWithPassword(
          email: 'fixture@example.com',
          password: 'fixture-only',
        );
        final service = ReceiptService(client: client);
        try {
          if (layaway) {
            await service.requestLayawayPayment(21, 20000, _receipt());
          } else {
            await service.resendSale(42, _receipt());
          }
        } on ReceiptException catch (error) {
          Error.throwWithStackTrace(
            error.cause ?? error,
            error.causeStack ?? StackTrace.current,
          );
        }
        final rpc = requests.singleWhere((r) => r.url.path.contains('/rpc/'));
        final body = jsonDecode(rpc.body) as Map;
        expect(
          rpc.url.path,
          layaway
              ? '/rest/v1/rpc/solicitar_abono_online'
              : '/rest/v1/rpc/reenviar_comprobante_venta_online',
        );
        expect(body[layaway ? 'p_id_plan' : 'p_id_venta'], layaway ? 21 : 42);
        expect(
          body[layaway ? 'p_comprobante' : 'p_comprobante_url'],
          startsWith('$_uid/${layaway ? 'abono' : 'venta'}/'),
        );
        if (layaway) expect(body['p_valor'], 20000);
        expect(
          requests.where(
            (r) =>
                r.url.path.contains('/rest/v1/') &&
                !r.url.path.contains('/rpc/'),
          ),
          isEmpty,
        );
      },
    );
  }
}
