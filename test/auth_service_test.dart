import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:modaplus/services/supabase_auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

class MemoryPkceStorage extends sb.GotrueAsyncStorage {
  final values = <String, String>{};
  @override
  Future<String?> getItem({required String key}) async => values[key];
  @override
  Future<void> setItem({required String key, required String value}) async {
    values[key] = value;
  }

  @override
  Future<void> removeItem({required String key}) async {
    values.remove(key);
  }
}

void main() {
  test('La recuperación envía una sola solicitud y vuelve a la app', () async {
    final requests = <http.Request>[];
    final client = sb.SupabaseClient(
      'https://example.supabase.co',
      'public-test-key',
      httpClient: MockClient((request) async {
        requests.add(request);
        return http.Response(
          '{}',
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
      authOptions: sb.AuthClientOptions(
        autoRefreshToken: false,
        pkceAsyncStorage: MemoryPkceStorage(),
      ),
    );
    addTearDown(client.dispose);
    await SupabaseAuthService(client: client)
        .resetPassword(' CLIENTE@EXAMPLE.COM ');
    expect(requests.length, 1);
    expect(requests.single.url.path, '/auth/v1/recover');
    expect(
      requests.single.url.queryParameters['redirect_to'],
      'store.modaplus://auth/callback',
    );
    expect(jsonDecode(requests.single.body)['email'], 'cliente@example.com');
  });

  test(
    'Una contraseña nueva requiere una sesión validada por el enlace',
    () async {
      final client = sb.SupabaseClient(
        'https://example.supabase.co',
        'public-test-key',
        httpClient: MockClient(
          (_) async => throw StateError('No debe hacer solicitudes'),
        ),
        authOptions: const sb.AuthClientOptions(autoRefreshToken: false),
      );
      addTearDown(client.dispose);
      await expectLater(
        SupabaseAuthService(client: client).updatePassword('Nueva123!'),
        throwsA(isA<AuthException>()),
      );
    },
  );
}
