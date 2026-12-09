import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/real_catalog_service.dart';
import '../widgets/product_tile.dart';
import '../widgets/app_refresh.dart';

class CatalogView extends StatefulWidget {
  final String? initialCategory;
  final Future<List<Product>>? products;
  final Future<List<Product>> Function()? loadProducts;
  const CatalogView({
    super.key,
    this.initialCategory,
    this.products,
    this.loadProducts,
  });
  @override
  State<CatalogView> createState() => _CatalogViewState();
}

class _CatalogViewState extends State<CatalogView> {
  late String? _category = widget.initialCategory;
  late Future<List<Product>> _products;
  String _search = '';
  int _sort = 0;
  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    _products =
        widget.loadProducts?.call() ??
        widget.products ??
        RealCatalogService.instance.load();
  }

  Future<void> _refreshData() async {
    setState(_refresh);
    await _products;
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Product>>(
    future: _products,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done && !snapshot.hasData) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError) {
        return RefreshableState(
          onRefresh: _refreshData,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off_outlined, size: 48),
                  const SizedBox(height: 16),
                  const Text(
                    'No pudimos cargar las prendas.',
                    textAlign: TextAlign.center,
                  ),
                  TextButton(
                    onPressed: () => setState(_refresh),
                    child: const Text('Volver a intentar'),
                  ),
                ],
              ),
            ),
          ),
        );
      }
      final products = snapshot.data ?? [];
      final categories = products.map((p) => p.category).toSet().toList()
        ..sort();
      final list = products
          .where(
            (p) =>
                (_category == null || p.category == _category) &&
                ('${p.name} ${p.sku}').toLowerCase().contains(
                  _search.toLowerCase(),
                ),
          )
          .toList();
      if (_sort != 0) {
        list.sort(
          (a, b) => _sort == 1
              ? a.price.compareTo(b.price)
              : b.price.compareTo(a.price),
        );
      }
      return LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth < 600
              ? 2
              : constraints.maxWidth < 900
              ? 3
              : 4;
          final width =
              (constraints.maxWidth - 40 - (columns - 1) * 12) / columns;
          final scale = MediaQuery.textScalerOf(context)
              .scale(1)
              .clamp(1.0, 1.6);

          final categoryChips = <Widget>[];
          for (final category in <String?>[null, ...categories]) {
            categoryChips.add(
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: ChoiceChip(
                  showCheckmark: false,
                  label: Text(
                    category ?? 'Todo',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  selected: _category == category,
                  onSelected: (_) =>
                      setState(() => _category = category),
                  selectedColor: const Color(0xFF286446),
                  labelStyle: const TextStyle(
                    color: Color(0xFF1E293B),
                    fontWeight: FontWeight.w600,
                  ),
                  backgroundColor:
                      _category == category
                          ? const Color(0xFF286446)
                          : Colors.white,
                  side: BorderSide(
                    color: _category == category
                        ? const Color(0xFF286446)
                        : const Color(0xFFB9C6CC),
                  ),
                ),
              ),
            );
          }

          return AppRefresh(
            onRefresh: () async {
              setState(_refresh);
              await _products;
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'ENCUENTRA TU PRÓXIMO FAVORITO',
                          style: TextStyle(
                            fontSize: 11,
                            letterSpacing: 1,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF286446),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Hecho para tu estilo.',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 20),
                        TextField(
                          onChanged: (v) => setState(() => _search = v),
                          decoration: const InputDecoration(
                            hintText: 'Buscar una prenda o referencia',
                            prefixIcon: Icon(Icons.search_rounded),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(children: categoryChips),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${list.length} opciones para ti',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                            DropdownButton<int>(
                              value: _sort,
                              underline: const SizedBox.shrink(),
                              style: Theme.of(context).textTheme.bodySmall,
                              items: const [
                                DropdownMenuItem(
                                  value: 0,
                                  child: Text('Recomendados'),
                                ),
                                DropdownMenuItem(
                                  value: 1,
                                  child: Text('Menor precio'),
                                ),
                                DropdownMenuItem(
                                  value: 2,
                                  child: Text('Mayor precio'),
                                ),
                              ],
                              onChanged: (v) => setState(() => _sort = v ?? 0),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (list.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 40),
                            child: Text(
                              'No encontramos prendas con estos filtros. Prueba otra búsqueda.',
                              textAlign: TextAlign.center,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  sliver: SliverGrid.builder(
                    itemCount: list.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 16,
                      mainAxisExtent: width * 1.3 + 150 * scale,
                    ),
                    itemBuilder: (_, i) => ProductTile(
                      key: ValueKey(list[i].id),
                      product: list[i],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}
