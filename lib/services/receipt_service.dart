import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

class ReceiptFile {
  final String name;
  final Uint8List bytes;
  final String mimeType;
  ReceiptFile({required this.name, required this.bytes})
    : mimeType = detectType(bytes) {
    if (name.trim().isEmpty ||
        bytes.isEmpty ||
        bytes.length > 1024 * 1024 ||
        mimeType.isEmpty) {
      throw const FormatException(
        'Adjunta una imagen PNG, JPG o PDF de máximo 1 MB.',
      );
    }
    final ext = name.split('.').last.toLowerCase();
    if (!({
              'image/png': ['png'],
              'image/jpeg': ['jpg', 'jpeg'],
              'application/pdf': ['pdf'],
            }[mimeType] ??
            [])
        .contains(ext)) {
      throw const FormatException(
        'El contenido del archivo no coincide con su extensión.',
      );
    }
  }
  static String detectType(Uint8List b) {
    if (b.length >= 8 &&
        b[0] == 137 &&
        b[1] == 80 &&
        b[2] == 78 &&
        b[3] == 71 &&
        b[4] == 13 &&
        b[5] == 10 &&
        b[6] == 26 &&
        b[7] == 10) {
      return 'image/png';
    }
    if (b.length >= 3 && b[0] == 255 && b[1] == 216 && b[2] == 255) {
      return 'image/jpeg';
    }
    if (b.length >= 5 &&
        b[0] == 37 &&
        b[1] == 80 &&
        b[2] == 68 &&
        b[3] == 70 &&
        b[4] == 45) {
      return 'application/pdf';
    }
    return '';
  }
}

class ReceiptException implements Exception {
  final String message;
  final Object? cause;
  final StackTrace? causeStack;
  const ReceiptException(this.message, {this.cause, this.causeStack});
  @override
  String toString() => message;
}

/// Mismos RPC y bucket privado de ModaPlus web. Nunca actualiza ventas ni
/// abonos directamente: la propiedad, el saldo y el estado los valida el RPC.
class ReceiptService {
  ReceiptService({this._client});
  static final instance = ReceiptService();
  final SupabaseClient? _client;
  SupabaseClient get _db => _client ?? Supabase.instance.client;

  Future<String> _upload(ReceiptFile file, String scope) async {
    final user = _db.auth.currentUser;
    if (user == null) {
      throw const ReceiptException(
        'Inicia sesión para adjuntar un comprobante.',
      );
    }
    final safe = file.name.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final path =
        '${user.id}/$scope/${DateTime.now().microsecondsSinceEpoch}-${safe.length > 180 ? safe.substring(safe.length - 180) : safe}';
    await _db.storage
        .from('comprobantes')
        .uploadBinary(
          path,
          file.bytes,
          fileOptions: FileOptions(contentType: file.mimeType, upsert: false),
        );
    return path;
  }

  Future<void> resendSale(int saleId, ReceiptFile receipt) async {
    if (saleId <= 0) throw const ReceiptException('El pedido no es válido.');
    await _submit(
      receipt,
      'venta',
      (path) => _db.rpc(
        'reenviar_comprobante_venta_online',
        params: {
          'p_id_venta': saleId,
          'p_comprobante_url': path,
          'p_comprobante_nombre': receipt.name,
        },
      ),
    );
  }

  Future<void> requestLayawayPayment(
    int planId,
    int amount,
    ReceiptFile receipt,
  ) async {
    if (planId <= 0 || amount <= 0) {
      throw const ReceiptException('Ingresa un valor de abono válido.');
    }
    await _submit(receipt, 'abono', (path) async {
      final result = await _db.rpc(
        'solicitar_abono_online',
        params: {
          'p_id_plan': planId,
          'p_valor': amount,
          'p_comprobante': path,
          'p_nombre': receipt.name,
        },
      );
      if (result is! num || result <= 0) {
        throw const ReceiptException(
          'No se confirmó el número de solicitud. Actualiza tus abonos antes de reintentar.',
        );
      }
      return result;
    });
  }

  /// Conserva el comprobante si no se puede confirmar la respuesta del servidor.
  Future<int> submitAdministrativeReceipt(
    ReceiptFile file,
    Future<int> Function(String) save,
  ) async {
    late int id;
    await _submit(file, 'administracion', (path) async {
      id = await save(path);
    });
    return id;
  }

  Future<void> _submit(
    ReceiptFile file,
    String scope,
    Future<dynamic> Function(String) submit,
  ) async {
    String? path;
    try {
      path = await _upload(file, scope);
      await submit(path);
    } on PostgrestException catch (e) {
      // Solo un rechazo SQL confirmado permite borrar el archivo subido.
      final code = e.code ?? '';
      if (path != null &&
          (code == 'P0001' ||
              code == '42501' ||
              code.startsWith('22') ||
              code.startsWith('23'))) {
        try {
          await _db.storage.from('comprobantes').remove([path]);
        } catch (_) {}
        throw ReceiptException(e.message);
      }
      throw const ReceiptException(
        'No se confirmó el envío. Actualiza el pedido o los abonos antes de volver a intentarlo.',
      );
    } on StorageException {
      throw const ReceiptException(
        'No se pudo adjuntar el archivo. Revisa tu conexión e inténtalo de nuevo.',
      );
    } on ReceiptException {
      rethrow;
    } catch (error, stack) {
      throw ReceiptException(
        'No se confirmó el envío. Revisa el estado antes de volver a intentarlo.',
        cause: error,
        causeStack: stack,
      );
    }
  }
}
