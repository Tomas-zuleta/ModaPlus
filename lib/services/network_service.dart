import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';

/// Utilidad para detectar si hay conexión a internet antes de hacer peticiones.
class NetworkService {
  NetworkService._();
  static final instance = NetworkService._();

  /// Verifica conectividad intentando resolver un host público.
  /// Retorna true si hay conexión, false si no.
  Future<bool> hasConnection({Duration timeout = const Duration(seconds: 5)}) async {
    try {
      final result = await InternetAddress.lookup('supabase.co')
          .timeout(timeout);
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } on SocketException {
      return false;
    } on TimeoutException {
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Ejecuta [action] con hasta [maxAttempts] reintentos si falla por red.
  /// Lanza el último error si todos los intentos fallan.
  Future<T> withRetry<T>(
    Future<T> Function() action, {
    int maxAttempts = 3,
    Duration delay = const Duration(seconds: 2),
    String? operationName,
  }) async {
    int attempt = 0;
    while (true) {
      attempt++;
      try {
        return await action();
      } on SocketException catch (e) {
        if (attempt >= maxAttempts) {
          throw NetworkException(
            'No hay conexión a internet. Revisa tu red y vuelve a intentar.',
            operation: operationName,
            cause: e,
          );
        }
        await Future.delayed(delay);
      } on TimeoutException catch (e) {
        if (attempt >= maxAttempts) {
          throw NetworkException(
            'La operación tardó demasiado. Revisa tu conexión.',
            operation: operationName,
            cause: e,
          );
        }
        await Future.delayed(delay);
      } on NetworkException {
        rethrow;
      } catch (e) {
        // Error no relacionado con red: no reintentar.
        rethrow;
      }
    }
  }

  /// Muestra un SnackBar con el mensaje de error si no hay conexión.
  static void showNoConnection(BuildContext context) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Color(0xFFB91C1C),
          content: Row(
            children: [
              Icon(Icons.wifi_off_rounded, color: Colors.white, size: 20),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Sin conexión a internet. Revisa tu red y vuelve a intentar.',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 5),
        ),
      );
    }
  }
}

/// Excepción específica de problemas de red.
class NetworkException implements Exception {
  final String message;
  final String? operation;
  final Object? cause;
  final StackTrace? stackTrace;

  NetworkException(
    this.message, {
    this.operation,
    this.cause,
    this.stackTrace,
  });

  @override
  String toString() =>
      'NetworkException: $message${operation != null ? ' (operación: $operation)' : ''}';
}
