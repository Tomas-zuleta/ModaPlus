import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/administrative_transactions.dart';
import '../services/receipt_service.dart';
import '../widgets/receipt_picker.dart';
import '../utils/app_colors.dart';
import '../utils/format.dart';

/// Formularios de operaciones comerciales. Los RPC del servidor son la
/// autoridad final sobre existencias, precios, permisos y estados.
class TransactionEntryPage extends StatefulWidget {
  final String module;
  const TransactionEntryPage({super.key, required this.module});
  @override
  State<TransactionEntryPage> createState() => _TransactionEntryPageState();
}

class _Line {
  int? variant;
  final quantity = TextEditingController(text: '1');
  final price = TextEditingController();
  void dispose() {
    quantity.dispose();
    price.dispose();
  }
}

class _TransactionEntryPageState extends State<TransactionEntryPage> {
  final _form = GlobalKey<FormState>();
  final _lines = <_Line>[_Line()];
  final _date = TextEditingController(
    text: DateTime.now().toIso8601String().substring(0, 10),
  );
  final _invoice = TextEditingController();
  final _discount = TextEditingController(text: '0');
  final _initial = TextEditingController();
  final _reason = TextEditingController();
  final _description = TextEditingController();
  final _transfer = TextEditingController();
  final Map<int, num> _balances = {};
  int? _party;
  int? _sale;
  String _payment = 'EFECTIVO';
  String _returnType = 'DINERO';
  bool _busy = false;
  bool _confirmed = false;
  ReceiptFile? _receipt;
  late final Future<void> _load;
  List<Map<String, dynamic>> _parties = [], _variants = [], _sales = [];

  bool get _purchase => widget.module == 'compras';
  bool get _layaway => widget.module == 'separe';
  bool get _return => widget.module == 'devoluciones';
  String get _partyTable => _purchase ? 'proveedores' : 'clientes';
  String get _partyId => _purchase ? 'id_proveedor' : 'id_cliente';
  String get _title => switch (widget.module) {
    'compras' => 'Nueva compra',
    'ventas' => 'Nueva venta',
    'separe' => 'Nuevo Plan Separe',
    'devoluciones' => 'Nueva devolución',
    _ => 'Nuevo registro',
  };

  String _relatedName(Object? value, String key) {
    final row = value is List ? (value.isEmpty ? null : value.first) : value;
    return row is Map ? (row[key]?.toString() ?? '') : '';
  }

  String _variantName(Map<String, dynamic> variant) {
    final product = _relatedName(variant['productos'], 'nombre_producto');
    final size = _relatedName(variant['tallas'], 'nombre_talla');
    final color = _relatedName(variant['colores'], 'nombre_color');
    return '${product.isEmpty ? 'Producto #${variant['id_producto']}' : product}'
      '${size.isEmpty ? '' : ' · Talla $size'}'
      '${color.isEmpty ? '' : ' · $color'}';
  }

  String _partyName(Map<String, dynamic> row) {
    if (_purchase) {
      return (row['razon_social'] ?? row['nombre_proveedor'] ?? 'Proveedor')
        .toString();
    }
    final name = '${row['nombres'] ?? ''} ${row['apellidos'] ?? ''}'.trim();
    return name.isEmpty ? 'Cliente #${row['id_cliente']}' : name;
  }

  Future<void> _chooseParty() async {
    String query = '';
    final value = await showModalBottomSheet<int>(
      context: context, isScrollControlled: true, useSafeArea: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, update) {
          final visible = _parties.where((row) {
            final label = '${_partyName(row)} ${row['identificacion'] ?? ''}'
              .toLowerCase();
            return label.contains(query.toLowerCase());
          }).toList();
          return SizedBox(
            height: MediaQuery.sizeOf(ctx).height * .76,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
              child: Column(children: [
                Center(child: Container(height: 5, width: 44,
                  decoration: BoxDecoration(color: Colors.black26,
                    borderRadius: BorderRadius.circular(10)))),
                const SizedBox(height: 16),
                Text(_purchase ? 'Buscar proveedor' : 'Buscar cliente',
                  style: Theme.of(ctx).textTheme.headlineSmall),
                const SizedBox(height: 14),
                TextField(
                  autofocus: true,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    labelText: _purchase ? 'Nombre del proveedor'
                      : 'Nombre o documento del cliente'),
                  onChanged: (text) => update(() => query = text),
                ),
                const SizedBox(height: 10),
                Expanded(child: visible.isEmpty
                  ? const Center(child: Text('No encontramos registros '
                      'con ese nombre.'))
                  : ListView.builder(
                      itemCount: visible.length,
                      itemBuilder: (ctx, index) {
                        final row = visible[index];
                        return Card(child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 7),
                          leading: Icon(_purchase
                            ? Icons.local_shipping_outlined
                            : Icons.person_outline),
                          title: Text(_partyName(row)),
                          subtitle: Text('${row['identificacion'] ?? ''}'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => Navigator.pop(ctx,
                            (row[_partyId] as num).toInt()),
                        ));
                      },
                    )),
              ]),
            ),
          );
        },
      ),
    );
    if (value != null && mounted) setState(() => _party = value);
  }

  Future<void> _chooseSale() async {
    String query = '';
    final value = await showModalBottomSheet<int>(
      context: context, isScrollControlled: true, useSafeArea: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, update) {
          final visible = _sales.where((sale) =>
            '${sale['id_venta']}'.contains(query)).toList();
          return SizedBox(
            height: MediaQuery.sizeOf(ctx).height * .7,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
              child: Column(children: [
                Text('Elegir venta original',
                  style: Theme.of(ctx).textTheme.headlineSmall),
                const SizedBox(height: 12),
                TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    labelText: 'Buscar número de venta'),
                  onChanged: (text) => update(() => query = text),
                ),
                const SizedBox(height: 12),
                Expanded(child: ListView(
                  children: [
                    for (final sale in visible)
                      Card(child: ListTile(
                        title: Text('Venta #${sale['id_venta']}'),
                        subtitle: Text('Estado: ${sale['estado']}'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.pop(ctx,
                          (sale['id_venta'] as num).toInt()),
                      )),
                  ],
                )),
              ]),
            ),
          );
        },
      ),
    );
    if (value != null && mounted) setState(() => _sale = value);
  }

  Future<void> _chooseVariant(int index) async {
    String query = '';
    final selected = await showModalBottomSheet<int>(
      context: context, isScrollControlled: true, useSafeArea: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, update) {
          final matches = _variants.where((v) {
            final name = _variantName(v).toLowerCase();
            return name.contains(query.toLowerCase()) ||
              '${v['id_variante']}'.contains(query);
          }).toList();
          return SizedBox(
            height: MediaQuery.sizeOf(sheetContext).height * 0.8,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
              child: Column(children: [
                Center(child: Container(width: 44, height: 5,
                  decoration: BoxDecoration(color: Colors.black26,
                    borderRadius: BorderRadius.circular(8)))),
                const SizedBox(height: 18),
                Text('Elige una prenda',
                  style: Theme.of(sheetContext).textTheme.headlineSmall),
                const SizedBox(height: 12),
                TextField(autofocus: true,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    labelText: 'Buscar nombre, talla o color'),
                  onChanged: (value) => update(() => query = value)),
                const SizedBox(height: 10),
                Expanded(child: ListView.builder(
                  itemCount: matches.length,
                  itemBuilder: (context, i) {
                    final variant = matches[i];
                    final stock = (variant['stock_actual'] as num?)?.toInt() ?? 0;
                    return Card(child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                      title: Text(_variantName(variant)),
                      subtitle: Text('Precio: COP ${variant['precio_venta']}'
                        ' · Disponibles: $stock'),
                      trailing: const Icon(Icons.add_circle_outline),
                      onTap: (!_purchase && !_return && stock <= 0)
                        ? null
                        : () => Navigator.pop(sheetContext,
                            (variant['id_variante'] as num).toInt()),
                    ));
                  },
                )),
              ]),
            ),
          );
        },
      ),
    );
    if (selected == null || !mounted) return;
    setState(() {
      _lines[index].variant = selected;
      final variant = _variants.firstWhere(
        (v) => (v['id_variante'] as num).toInt() == selected);
      if (!_purchase && !_return) {
        _lines[index].price.text = '${variant['precio_venta'] ?? ''}';
      }
    });
  }

  double get _previewTotal {
    if (_return) return 0;
    final subtotal = _lines.fold<double>(0, (sum, line) {
      final quantity = int.tryParse(line.quantity.text) ?? 0;
      final price = double.tryParse(line.price.text.replaceAll(',', '.')) ?? 0;
      return sum + quantity * price;
    });
    final discount = widget.module == 'ventas'
      ? (double.tryParse(_discount.text.replaceAll(',', '.')) ?? 0)
      : 0.0;
    return (subtotal - discount).clamp(0.0, double.infinity);
  }

  @override
  void initState() {
    super.initState();
    _load = _loadOptions();
  }

  Future<void> _loadOptions() async {
    final db = Supabase.instance.client;
    final parties = await db.from(_partyTable).select('*').limit(300);
    final variants = await db.from('variantes_producto')
      .select('id_variante,id_producto,precio_venta,stock_actual,estado,'
        'productos(nombre_producto),tallas(nombre_talla),colores(nombre_color)')
      .eq('estado', 'ACTIVO').limit(500);
    final sales = _return
        ? await db
              .from('ventas')
              .select('id_venta,id_cliente,estado')
              .limit(300)
        : <Map<String, dynamic>>[];
    _parties = parties.map((e) => Map<String, dynamic>.from(e)).toList();
    _variants = variants.map((e) => Map<String, dynamic>.from(e)).toList();
    _sales = sales.map((e) => Map<String, dynamic>.from(e)).toList();
    if (widget.module == 'ventas' && _parties.isNotEmpty) {
      final balances = await db.rpc(
        'saldos_clientes',
        params: {'p_clientes': _parties.map((p) => p['id_cliente']).toList()},
      );
      for (final row in balances as List) {
        _balances[(row['id_cliente'] as num).toInt()] =
            num.tryParse('${row['saldo']}') ?? 0;
      }
    }
  }

  @override
  void dispose() {
    _date.dispose();
    _invoice.dispose();
    _discount.dispose();
    _initial.dispose();
    _reason.dispose();
    _description.dispose();
    _transfer.dispose();
    for (final line in _lines) {
      line.dispose();
    }
    super.dispose();
  }

  String? _positive(String? value) {
    final number = num.tryParse((value ?? '').replaceAll(',', '.'));
    return number == null || number <= 0
        ? 'Introduce un valor mayor a cero'
        : null;
  }

  String? _nonNegative(String? value) {
    final number = num.tryParse((value ?? '').replaceAll(',', '.'));
    return number == null || number < 0
        ? 'Introduce un valor no negativo'
        : null;
  }

  double get _total => _lines.fold<double>(
    0,
    (sum, line) =>
        sum +
        (double.tryParse(line.quantity.text) ?? 0) *
            (double.tryParse(line.price.text) ?? 0),
  );
  num get _credit =>
      widget.module == 'ventas' ? (_balances[_party] ?? 0).clamp(0, _total) : 0;
  num get _remaining => _total - _credit;
  double _number(String value) => double.parse(value.replaceAll(',', '.'));
  DateTime _twoMonths(DateTime start) {
    final monthIndex = start.month + 2;
    final firstOfNext = DateTime(start.year, monthIndex + 1, 1);
    final lastOfMonth = firstOfNext.subtract(const Duration(days: 1)).day;
    return DateTime(
      start.year,
      monthIndex,
      start.day > lastOfMonth ? lastOfMonth : start.day,
    );
  }

  Future<void> _save() async {
    if (_busy || !_confirmed || !_form.currentState!.validate()) return;
    if ((_payment == 'TRANSFERENCIA' || _payment == 'MIXTO') &&
        (_layaway || _remaining > 0) &&
        _receipt == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Adjunta el comprobante de transferencia.'),
        ),
      );
      return;
    }
    if ((_return ? _sale : _party) == null ||
        _lines.any((e) => e.variant == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Selecciona el cliente/proveedor o venta y todas las variantes.',
          ),
        ),
      );
      return;
    }
    final ids = _lines.map((e) => e.variant).toList();
    if (ids.toSet().length != ids.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Agrupa las variantes repetidas en una sola línea.'),
        ),
      );
      return;
    }
    final now = _date.text;
    if (_payment == 'MIXTO' &&
        (_number(_transfer.text) >= _remaining ||
            _number(_transfer.text) <= 0)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'La transferencia debe ser menor al valor pendiente; el resto se cobra en efectivo.',
          ),
        ),
      );
      return;
    }
    final total = _return
        ? 0.0
        : _lines.fold<double>(
            0,
            (sum, line) =>
                sum + _number(line.quantity.text) * _number(line.price.text),
          );
    final details = _lines.map((line) {
      final quantity = int.parse(line.quantity.text);
      final price = _return ? 0.0 : _number(line.price.text);
      if (_purchase) {
        return <String, dynamic>{
          'id_compra': 0,
          'id_variante': line.variant!,
          'cantidad': quantity,
          'costo_unitario': price,
        };
      }
      if (_return) {
        return <String, dynamic>{
          'id_variante': line.variant!,
          'cantidad': quantity,
          'motivo': _reason.text.trim(),
          'descripcion': _description.text.trim(),
        };
      }
      if (_layaway) {
        return <String, dynamic>{
          'id_plan_separe': 0,
          'id_variante': line.variant!,
          'cantidad': quantity,
          'precio_unitario': price,
        };
      }
      return <String, dynamic>{
        'id_variante': line.variant!,
        'cantidad': quantity,
        'precio_unitario': price,
        'subtotal': quantity * price,
      };
    }).toList();
    final discount = _number(_discount.text);
    if (!_purchase && !_layaway && !_return && discount > total) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El descuento supera el subtotal.')),
      );
      return;
    }
    if (_layaway &&
        _number(_initial.text) <
            _lines.fold<double>(
              0,
              (sum, line) => sum + 20000 * int.parse(line.quantity.text),
            )) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('La cuota inicial mínima es \$20.000 por prenda.'),
        ),
      );
      return;
    }
    setState(() => _busy = true);
    try {
      final service = AdministrativeTransactions.instance;
      Future<int> persist(String? receiptPath) async => switch (widget.module) {
        'compras' => await service.savePurchase({
          'id_compra': 0,
          'id_proveedor': _party,
          'fecha_compra': now,
          'fecha_registro': now,
          'factura': _invoice.text.trim(),
          'tipo_pago': 'CONTADO',
          'estado': 'ACTIVA',
        }, details),
        'ventas' => await service.saveSale({
          'id_venta': 0,
          'id_cliente': _party,
          'fecha_venta': now,
          'metodo_pago': _payment,
          'subtotal': total,
          'descuento': discount,
          'total_venta': total - discount,
          'saldo_aplicado': _credit,
          'pago_transferencia': _payment == 'MIXTO'
              ? _number(_transfer.text)
              : null,
          'pago_efectivo': _payment == 'MIXTO'
              ? _remaining - _number(_transfer.text)
              : null,
          'estado': 'APROBADA',
          'origen': 'ADMIN',
          'comprobante_url': receiptPath,
          'comprobante_nombre': _receipt?.name,
        }, details),
        'separe' => await service.saveLayaway({
          'id_plan_separe': 0,
          'id_cliente': _party,
          'fecha_inicio': now,
          'fecha_vencimiento': _twoMonths(DateTime.parse(now))
              .toIso8601String()
              .substring(0, 10),
          'estado': 'ACTIVO',
          'abono_inicial': _number(_initial.text),
          'metodo_abono_inicial': _payment,
          'comprobante_inicial': receiptPath,
          'comprobante_inicial_nombre': _receipt?.name,
        }, details),
        'devoluciones' => await service.saveReturn({
          'id_devolucion': 0,
          'id_venta': _sale,
          'fecha_devolucion': now,
          'motivo': _reason.text.trim().toUpperCase(),
          'descripcion': _description.text.trim(),
          'tipo_respuesta': _returnType,
          'estado': 'ACTIVA',
          'fecha_estado': now,
          'cambio': null,
        }, details),
        _ => throw StateError('Módulo no soportado'),
      };
      final id =
          _receipt != null &&
              (_payment == 'TRANSFERENCIA' || _payment == 'MIXTO')
          ? await ReceiptService.instance.submitAdministrativeReceipt(
              _receipt!,
              persist,
            )
          : await persist(null);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Operación #$id registrada por Supabase')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('No se pudo registrar: $e')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_title)),
    body: FutureBuilder<void>(future: _load, builder: (context, snapshot) {
      if (snapshot.hasError) {
        return const Center(child: Text(
          'No se pudieron cargar los datos. Revisa permisos y conexión.'));
      }
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      return Form(key: _form, child: ListView(
        padding: const EdgeInsets.all(16), children: [
          const Card(child: Padding(padding: EdgeInsets.all(16),
            child: Text('Completa los pasos en orden. Al finalizar, '
              'revisa los valores antes de guardar. '
              'Supabase verifica existencias y permisos.'))),
          const SizedBox(height: 12),
          Text('1. ${_purchase ? 'Proveedor' : _return ? 'Venta original' : 'Cliente'}',
            style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          Card(child: ListTile(
            leading: Icon(_return ? Icons.receipt_long_outlined
              : _purchase ? Icons.local_shipping_outlined : Icons.person_outline),
            title: Text(_return
              ? (_sale == null ? 'Toca para elegir la venta' : 'Venta #$_sale')
              : (_party == null
                ? (_purchase ? 'Toca para elegir proveedor' : 'Toca para elegir cliente')
                : _partyName(_parties.firstWhere((p) =>
                    (p[_partyId] as num).toInt() == _party)))),
            subtitle: Text(_return ? 'Consultar ventas registradas'
              : _purchase ? 'Buscar proveedor por nombre'
              : 'Buscar cliente por nombre o documento'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _return ? _chooseSale : _chooseParty,
          )),
          const SizedBox(height: 12),
          TextFormField(controller: _date, readOnly: true,
            decoration: const InputDecoration(labelText: 'Fecha (hoy)')),
          if (_purchase) TextFormField(controller: _invoice,
            decoration: const InputDecoration(labelText: 'Factura del proveedor'),
            validator: (v) => (v ?? '').trim().isEmpty ? 'Obligatoria' : null),
          if (!_purchase && !_return) DropdownButtonFormField<String>(
            initialValue: _payment,
            decoration: const InputDecoration(labelText: 'Método de pago'),
            items: const ['EFECTIVO', 'TRANSFERENCIA', 'QR'].map((v) =>
              DropdownMenuItem(value: v, child: Text(v))).toList(),
            onChanged: (v) => setState(() => _payment = v ?? _payment)),
          if (_return) ...[
            TextFormField(controller: _reason,
              decoration: const InputDecoration(labelText: 'Motivo'),
              validator: (v) => (v ?? '').trim().isEmpty ? 'Obligatorio' : null),
            TextFormField(controller: _description,
              decoration: const InputDecoration(labelText: 'Descripción')),
            DropdownButtonFormField<String>(initialValue: _returnType,
              decoration: const InputDecoration(labelText: 'Respuesta (devolución de dinero)'),
              items: const ['DINERO'].map((v) =>
                DropdownMenuItem(value: v, child: Text(v))).toList(),
              onChanged: (v) => setState(() => _returnType = v ?? _returnType)),
          ],
          const SizedBox(height: 24),
          Text('2. Elige los productos', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            'Busca una prenda por su nombre, talla o color.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 14),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < _lines.length; i++)
            Card(
              key: ObjectKey(_lines[i]),
              margin: const EdgeInsets.only(bottom: 14),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(
                          radius: 18,
                          backgroundColor: Color(0xFFF1F5F9),
                          child: Icon(
                            Icons.checkroom_outlined,
                            size: 20,
                            color: Color(0xFF286446),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _lines[i].variant == null
                                    ? 'Selecciona una prenda'
                                    : _variantName(
                                        _variants.firstWhere(
                                          (v) =>
                                              (v['id_variante'] as num)
                                                  .toInt() ==
                                              _lines[i].variant,
                                        ),
                                      ),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _lines[i].variant == null
                                    ? 'Toca para elegir una prenda'
                                    : 'Talla y color disponibles',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right,
                          color: Color(0xFF64748B),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Cantidad',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.mutedLabel,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _lines[i].quantity,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  hintText: '1',
                                  isDense: true,
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 14,
                                  ),
                                ),
                                onChanged: (_) => setState(() {}),
                                validator: (v) {
                                  final n = int.tryParse(v ?? '');
                                  return n == null || n <= 0
                                      ? 'Cantidad entera positiva'
                                      : null;
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        if (!_return) Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Precio unitario',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.mutedLabel,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _lines[i].price,
                                keyboardType: const TextInputType
                                    .numberWithOptions(decimal: true),
                                decoration: InputDecoration(
                                  hintText: '0',
                                  isDense: true,
                                  labelText: _purchase
                                      ? 'Costo unitario'
                                      : 'Precio unitario',
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 14,
                                  ),
                                ),
                                validator: _positive,
                                onChanged: (_) => setState(() {}),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (_lines.length > 1)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () => setState(() {
                            final line = _lines.removeAt(i);
                            line.dispose();
                          }),
                          icon: const Icon(
                            Icons.remove_circle_outline,
                            size: 18,
                          ),
                          label: const Text(
                            'Quitar línea',
                            style: TextStyle(fontSize: 13),
                          ),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          OutlinedButton.icon(
            onPressed: () => setState(() => _lines.add(_Line())),
            icon: const Icon(Icons.add, size: 20),
            label: const Text('Agregar producto',
                style: TextStyle(fontSize: 14)),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              minimumSize: Size(double.infinity, 50),
            ),
          ),
          if (widget.module == 'ventas') TextFormField(controller: _discount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Descuento total'),
            validator: _nonNegative,
            onChanged: (_) => setState(() {})),
          if (_layaway) TextFormField(controller: _initial,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Abono inicial'),
            validator: _positive),
          const SizedBox(height: 20),
          Text('3. Revisa antes de guardar',
            style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          if (!_return)
            Card(child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(children: [
                const Expanded(child: Text('Total de la operación',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
                Text('COP ${_previewTotal.toStringAsFixed(0)}',
                  style: Theme.of(context).textTheme.titleMedium),
              ]),
            )),
          CheckboxListTile(value: _confirmed,
            title: const Text('Revisé el cliente, las prendas y los valores.'),
            onChanged: _busy ? null : (v) =>
              setState(() => _confirmed = v ?? false)),
          FilledButton.icon(
            onPressed: _busy || !_confirmed ? null : _save,
            icon: const Icon(Icons.save_outlined),
            label: Text(_busy ? 'Guardando...' : 'Guardar ${_title.toLowerCase()}')),
          const SizedBox(height: 20),
        ]));
    }),
  );
}
