import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/admin_permissions.dart';
import '../widgets/app_refresh.dart';
import 'administration_editor_page.dart';

/// Solo productos y variantes del catálogo móvil. RLS valida cada escritura.
class MobileCatalogAdminPage extends StatefulWidget {
  const MobileCatalogAdminPage({super.key});
  @override
  State<MobileCatalogAdminPage> createState() => _MobileCatalogAdminPageState();
}

class _MobileCatalogAdminPageState extends State<MobileCatalogAdminPage> {
  bool _variants = false;
  bool _busy = false;
  String _search = '';
  Set<String> _permissions = {};
  late Future<List<Map<String, dynamic>>> _rows;
  String get _table => _variants ? 'variantes_producto' : 'productos';
  String get _pk => _variants ? 'id_variante' : 'id_producto';
  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _rows = _load();
  }

  Future<List<Map<String, dynamic>>> _load() async {
    final table = _table;
    final key = _pk;
    final variants = _variants;
    final access = AdminPermissions.instance;
    await access.require('inventario', 'view');
    final allowed = await Future.wait(
      ['create', 'edit', 'delete'].map((a) => access.can('inventario', a)),
    );
    _permissions = {
      for (var i = 0; i < allowed.length; i++)
        if (allowed[i]) ['create', 'edit', 'delete'][i],
    };
    final columns = variants
        ? '*,productos(nombre_producto),tallas(nombre_talla),colores(nombre_color)'
        : '*';
    final result = <Map<String, dynamic>>[];
    for (var offset = 0; ; offset += 200) {
      final batch = await Supabase.instance.client
          .from(table)
          .select(columns)
          .order(key)
          .range(offset, offset + 199);
      result.addAll(batch);
      if (batch.length < 200) break;
    }
    return result;
  }

  Future<void> _refresh() async {
    setState(_reload);
    await _rows;
  }

  Future<void> _edit([Map<String, dynamic>? record]) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AdministrationEditorPage(table: _table, record: record),
      ),
    );
    if (saved == true && mounted) await _refresh();
  }

  Future<void> _delete(Map<String, dynamic> row) async {
    if (_busy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar del catálogo?'),
        content: const Text(
          'Esta acción es permanente. Si el registro tiene movimientos asociados, la base de datos puede impedir su eliminación. Puedes editarlo y dejarlo inactivo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Volver'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await AdminPermissions.instance.require('inventario', 'delete');
      final deleted = await Supabase.instance.client
          .from(_table)
          .delete()
          .eq(_pk, row[_pk])
          .select(_pk);
      if (deleted.length != 1) {
        throw StateError('No se confirmó la eliminación. Revisa tus permisos.');
      }
      await _refresh();
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Registro eliminado')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('No se pudo eliminar: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  String _label(Map<String, dynamic> row) => _variants
      ? '${row['productos']?['nombre_producto'] ?? 'Producto'} · ${row['tallas']?['nombre_talla'] ?? ''} · ${row['colores']?['nombre_color'] ?? ''}'
      : '${row['nombre_producto'] ?? ''}';
  @override
  Widget build(
    BuildContext context,
  ) => FutureBuilder<List<Map<String, dynamic>>>(
    future: _rows,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return RefreshableState(
          onRefresh: _refresh,
          child: Center(
            child: Text('No pudimos cargar el catálogo: ${snapshot.error}'),
          ),
        );
      }
      if (!snapshot.hasData ||
          snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      final rows = snapshot.data!.where(
        (r) => '${_label(r)} ${r['referencia'] ?? ''}'.toLowerCase().contains(
          _search.toLowerCase(),
        ),
      );
      return AppRefresh(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Tu catálogo.',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            const Text('Administra las prendas que ven tus clientes.'),
            const SizedBox(height: 20),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Productos')),
                ButtonSegment(value: true, label: Text('Variantes')),
              ],
              selected: {_variants},
              onSelectionChanged: _busy
                  ? null
                  : (v) => setState(() {
                      _variants = v.single;
                      _reload();
                    }),
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Buscar en el catálogo',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _search = v),
            ),
            if (_permissions.contains('create'))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: FilledButton.icon(
                  onPressed: _busy ? null : () => _edit(),
                  icon: const Icon(Icons.add),
                  label: Text(_variants ? 'Crear variante' : 'Crear producto'),
                ),
              ),
            if (rows.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text('No hay registros para mostrar.'),
              ),
            for (final row in rows)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _label(row),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${row['referencia'] ?? '#${row[_pk]}'} · ${row['estado']}',
                      ),
                      if (_variants)
                        Text(
                          'Stock: ${row['stock_actual']} · Precio: \$${row['precio_venta']}',
                        ),
                      Wrap(
                        spacing: 8,
                        children: [
                          if (_permissions.contains('edit'))
                            TextButton.icon(
                              onPressed: _busy ? null : () => _edit(row),
                              icon: const Icon(Icons.edit_outlined),
                              label: const Text('Editar'),
                            ),
                          if (_permissions.contains('delete'))
                            TextButton.icon(
                              onPressed: _busy ? null : () => _delete(row),
                              icon: const Icon(Icons.delete_outline),
                              label: const Text('Eliminar'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}
