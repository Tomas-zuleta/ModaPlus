import 'package:supabase_flutter/supabase_flutter.dart';
import 'admin_permissions.dart';

/// Consultas reales de solo lectura. RLS se aplica con el JWT del usuario.
class SupabaseDataService {
  SupabaseDataService._();
  static final instance = SupabaseDataService._();
  SupabaseClient get _db => Supabase.instance.client;

  Future<void> changeSaleStatus(int id, String target) async {
    try {
      await AdminPermissions.instance.require('ventas', 'edit');
    } on StateError catch (_) {
      throw StateError(
        'No tienes permiso para editar ventas. '
        'Pide al administrador que te asigne el rol con permiso "ventas:editar".',
      );
    }
    if (target == 'ANULADA') {
      try {
        await AdminPermissions.instance.require('ventas', 'annul');
      } on StateError catch (_) {
        throw StateError(
          'No tienes permiso para anular ventas. '
          'Pide al administrador que te asigne el permiso "ventas:anular".',
        );
      }
    }
    final sale = await _db.from('ventas').select('*').eq('id_venta', id).single();
    const transitions = {
      'PENDIENTE': ['APROBADA', 'ANULADA'],
      'APROBADA': ['COMPLETADA', 'ANULADA'],
    };
    if (!(transitions[sale['estado']] ?? []).contains(target)) {
      throw StateError('El estado cambió. Actualiza el pedido antes de continuar.');
    }
    final lines = await saleLines(id);
    await _db.rpc('guardar_venta', params: {
      'p_venta': {
        for (final key in ['id_venta', 'id_cliente', 'fecha_venta', 'metodo_pago',
          'pago_transferencia', 'pago_efectivo', 'subtotal', 'descuento', 'total_venta',
          'saldo_aplicado', 'origen', 'comprobante_url', 'comprobante_nombre']) key: sale[key],
        'estado': target,
      },
      'p_detalles': [for (final line in lines) {
        for (final key in ['id_variante', 'cantidad', 'precio_unitario', 'subtotal']) key: line[key],
      }],
    });
  }

  /// Paginación estable: los indicadores no se calculan sobre un límite de 500.
  Future<List<Map<String, dynamic>>> _all(String table, String columns,
      String key) async {
    final result = <Map<String, dynamic>>[];
    const size = 200;
    for (var offset = 0; ; offset += size) {
      final rows = await _db.from(table).select(columns).order(key)
          .range(offset, offset + size - 1);
      result.addAll(rows.map((r) => Map<String, dynamic>.from(r)));
      if (rows.length < size) return result;
    }
  }

  Future<List<Map<String, dynamic>>> layawaysForAdmin() async {
    await AdminPermissions.instance.require('separe', 'view');
    return _all('planes_separe',
      'id_plan_separe,id_cliente,fecha_inicio,fecha_vencimiento,estado,destino_abonos,'
      'clientes(nombres,apellidos),detalles_plan_separe(cantidad,precio_unitario,'
      'variantes_producto(productos(nombre_producto),tallas(nombre_talla),colores(nombre_color))),'
      'abonos_separe(id_abono,fecha_abono,valor_abono,estado)', 'id_plan_separe');
  }

  Future<List<Map<String, dynamic>>> metricSales() async {
    await AdminPermissions.instance.require('dashboard', 'view');
    return _all('ventas', 'id_venta,fecha_venta,total_venta,estado,'
      'detalles_venta(id_variante,cantidad)', 'id_venta');
  }

  Future<List<Map<String, dynamic>>> metricProducts() => _all('productos',
      'id_producto,nombre_producto,estado,variantes_producto(id_variante)', 'id_producto');

  Future<List<Map<String, dynamic>>> metricPlans() => _all('planes_separe',
      'id_plan_separe,estado,detalles_plan_separe(cantidad,precio_unitario),'
      'abonos_separe(valor_abono,estado)', 'id_plan_separe');

  /// RPC compartido con la web; la autorización la aplica Supabase.
  Future<void> rejectOnlineSale(int id, String reason) async {
    if (_db.auth.currentUser == null) throw StateError('Sesión requerida');
    if (id <= 0 || reason.trim().isEmpty) {
      throw ArgumentError('Venta y motivo obligatorios');
    }
    await _db.rpc('rechazar_venta_online',
      params: {'p_id_venta': id, 'p_motivo': reason.trim()});
  }

  /// Datos para revisión previa de una aprobación. Sin mutaciones.
  /// Una venta puede requerir lógica adicional en guardar_venta.
  Future<List<Map<String, dynamic>>> saleLines(int id) async {
    if (_db.auth.currentUser == null) throw StateError('Sesión requerida');
    final rows = await _db.from('detalles_venta')
      .select('*').eq('id_venta', id);
    return rows.map((r) => Map<String, dynamic>.from(r)).toList();
  }

  /// La Edge Function valida el rol y comprueba que la venta esté APROBADA.
  Future<void> sendApprovedEmail(int saleId) async {
    if (_db.auth.currentSession == null) throw StateError('Sesión requerida');
    if (saleId <= 0) throw ArgumentError('Venta inválida');
    final response = await _db.functions.invoke('send-order-approved',
      body: {'saleId': saleId});
    if (response.status < 200 || response.status >= 300) {
      throw StateError('No se pudo enviar la confirmación');
    }
  }

  Future<int> _clientId() async {
    final user = _db.auth.currentUser;
    if (user == null) throw StateError('Sesión requerida');
    final account = await _db.from('usuarios').select('id_cliente,estado')
      .eq('auth_user_id', user.id).maybeSingle();
    if (account == null || account['estado'] != 'ACTIVO' ||
        account['id_cliente'] == null) {
      throw StateError('Cuenta sin cliente activo');
    }
    return (account['id_cliente'] as num).toInt();
  }

  Future<List<Map<String, dynamic>>> inventoryForAdmin() async {
    final rows = await _db.from('variantes_producto')
      .select('id_variante,id_producto,stock_actual,estado')
      .order('id_variante', ascending: false).limit(500);
    return rows.map((r) => Map<String, dynamic>.from(r)).toList();
  }

  Future<List<Map<String, dynamic>>> salesForAdmin({int limit = 500}) async {
    final rows = await _db.from('ventas')
      .select('id_venta,id_cliente,fecha_venta,total_venta,estado,origen,clientes(nombres,apellidos)')
      .order('fecha_venta', ascending: false).limit(limit);
    return rows.map((r) => Map<String, dynamic>.from(r)).toList();
  }

  Future<List<Map<String, dynamic>>> plansForAdmin() async {
    final rows = await _db.from('planes_separe')
      .select('id_plan_separe,id_cliente,fecha_inicio,fecha_vencimiento,estado')
      .order('fecha_inicio', ascending: false).limit(500);
    return rows.map((r) => Map<String, dynamic>.from(r)).toList();
  }

  /// El acceso al comprobante depende de RLS y Storage policies.
  /// Nunca se construyen URLs públicas ni se devuelve una service_role key.
  Future<Map<String, dynamic>> saleDetail(int id) async {
    if (_db.auth.currentUser == null) throw StateError('Sesión requerida');
    final row = await _db.from('ventas')
      .select('id_venta,id_cliente,fecha_venta,metodo_pago,total_venta,estado,origen,comprobante_url,comprobante_nombre,motivo_rechazo')
      .eq('id_venta', id).single();
    return Map<String, dynamic>.from(row);
  }

  Future<String?> receiptSignedUrl(String path) async {
    if (_db.auth.currentUser == null) {
      throw StateError('Sesión requerida');
    }
    if (path.isEmpty ||
        path.startsWith('/') ||
        path.contains('..') ||
        path.contains('://')) {
      throw StateError('Ruta de comprobante inválida');
    }
    return _db.storage.from('comprobantes').createSignedUrl(path, 120);
  }

  Future<List<Map<String, dynamic>>> myOrders() async {
    final id = await _clientId();
    final rows = await _db.from('ventas')
      .select('id_venta,fecha_venta,metodo_pago,subtotal,total_venta,estado,origen,motivo_rechazo,fecha_limite_pago,fecha_entrega,clientes(nombres,apellidos)')
      .eq('id_cliente', id).order('fecha_venta', ascending: false).limit(100);
    return rows.map((r) => Map<String, dynamic>.from(r)).toList();
  }

  Future<List<Map<String, dynamic>>> myPlans() async {
    final id = await _clientId();
    final rows = await _db.from('planes_separe')
      .select('id_plan_separe,fecha_inicio,fecha_vencimiento,estado,fecha_estado,'
        'detalles_plan_separe(cantidad,precio_unitario),'
        'abonos_separe(valor_abono,fecha_abono,estado),'
        'solicitudes_abono_online(id_solicitud,valor_abono,estado,fecha_solicitud,motivo_rechazo)')
      .eq('id_cliente', id).order('fecha_inicio', ascending: false).limit(100);
    return rows.map((r) => Map<String, dynamic>.from(r)).toList();
  }

  Future<List<Map<String, dynamic>>> recentSalesForAdmin() =>
      salesForAdmin(limit: 100);
}
