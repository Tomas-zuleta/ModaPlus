import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../data/app_store.dart';
import 'supabase_auth_service.dart';

enum SessionPhase { loading, signedOut, signedIn, recovery, failed }

/// Se suscribe antes de inicializar Supabase para conservar también el evento
/// de recuperación cuando el enlace inicia la aplicación desde cero.
class AuthSessionController extends ChangeNotifier {
  AuthSessionController._();
  static final instance = AuthSessionController._();
  StreamSubscription<sb.AuthState>? _subscription;
  SessionPhase phase = SessionPhase.loading;
  String? error;
  bool _manual = false;
  int _revision = 0;

  void attach(sb.SupabaseClient client) {
    _subscription?.cancel();
    _subscription = client.auth.onAuthStateChange.listen(
      (state) {
        if (state.event == sb.AuthChangeEvent.passwordRecovery) {
          _revision++;
          AppStore.instance.endSession();
          _set(SessionPhase.recovery);
        } else if (state.event == sb.AuthChangeEvent.signedOut) {
          _revision++;
          AppStore.instance.endSession();
          _set(SessionPhase.signedOut);
        } else if (state.event == sb.AuthChangeEvent.signedIn &&
            !_manual &&
            phase != SessionPhase.recovery) {
          unawaited(restore());
        }
      },
      onError: (Object _) {
        error = 'El enlace no es válido o ha vencido. Solicita uno nuevo.';
        if (phase != SessionPhase.signedIn) _set(SessionPhase.failed);
      },
    );
  }

  void _set(SessionPhase value) {
    phase = value;
    notifyListeners();
  }

  void _enter(AuthAccount account) {
    AppStore.instance.startSession(
      name: account.name,
      email: account.email,
      role: account.role,
      phone: account.phone,
      address: account.address,
    );
    error = null;
    _set(SessionPhase.signedIn);
  }

  Future<void> restore() async {
    if (phase == SessionPhase.recovery) return;
    final revision = ++_revision;
    final client = sb.Supabase.instance.client;
    if (client.auth.currentSession == null) {
      _set(SessionPhase.signedOut);
      return;
    }
    _set(SessionPhase.loading);
    try {
      // getUser verifica la sesión remota antes de restaurar el perfil local.
      await client.auth.getUser();
      final account = await SupabaseAuthService.instance.restoreAccount();
      if (revision == _revision) _enter(account);
    } catch (e) {
      if (revision != _revision) return;
      error = e is AuthException
          ? e.message
          : 'No pudimos recuperar tu cuenta. Revisa tu conexión y reintenta.';
      _set(SessionPhase.failed);
    }
  }

  Future<void> signIn(String email, String password) async {
    _manual = true;
    final revision = ++_revision;
    try {
      final account = await SupabaseAuthService.instance.signIn(
        email,
        password,
      );
      if (revision == _revision) _enter(account);
    } finally {
      _manual = false;
    }
  }

  Future<bool> register(
    String email,
    String password,
    CustomerRegistration customer,
  ) async {
    _manual = true;
    final revision = ++_revision;
    try {
      final active = await SupabaseAuthService.instance.register(
        email,
        password,
        customer,
      );
      if (active && revision == _revision) {
        _enter(await SupabaseAuthService.instance.currentAccount());
      }
      return active;
    } finally {
      _manual = false;
    }
  }

  Future<void> finishRecovery(String password) async {
    await SupabaseAuthService.instance.updatePassword(password);
    await signOut();
  }

  Future<void> signOut() async {
    await SupabaseAuthService.instance.signOut();
    _revision++;
    AppStore.instance.endSession();
    error = null;
    _set(SessionPhase.signedOut);
  }
}
