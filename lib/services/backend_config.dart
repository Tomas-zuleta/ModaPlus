import 'package:flutter/foundation.dart';

/// Configuración pública del mismo proyecto utilizado por ModaPlus web.
/// RLS y los RPC del servidor siguen validando cada operación.
class BackendConfig {
  BackendConfig._();
  static const url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://rdjfzdtqpuyvtkfzrrnx.supabase.co',
  );
  static const publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_cP9fnXt9FFoYMuBvlbbQ3Q_gcIgMBk2',
  );
  static String? get authRedirect =>
      kIsWeb ? null : 'store.modaplus://auth/callback';
}
