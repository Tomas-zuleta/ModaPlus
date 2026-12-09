import 'package:flutter/material.dart';

class PaginatedRecords<T> extends StatefulWidget {
  final List<T> items;
  final Widget Function(BuildContext, T) itemBuilder;
  const PaginatedRecords({
    super.key,
    required this.items,
    required this.itemBuilder,
  });

  @override
  State<PaginatedRecords<T>> createState() => _PaginatedRecordsState<T>();
}

class _PaginatedRecordsState<T> extends State<PaginatedRecords<T>> {
  static const _size = 10;
  int _page = 0;
  final _anchor = GlobalKey();

  void _changePage(int page) {
    setState(() => _page = page);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final anchor = _anchor.currentContext;
      if (anchor != null) {
        Scrollable.ensureVisible(
          anchor,
          duration: const Duration(milliseconds: 200),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.items.length;
    if (count == 0) return const SizedBox.shrink();
    final pages = (count / _size).ceil();
    _page = _page.clamp(0, pages - 1);
    final start = _page * _size;
    final end = (start + _size).clamp(0, count);
    return Column(
      key: _anchor,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text('Mostrando ${start + 1}–$end de $count registros'),
        ),
        for (final item in widget.items.sublist(start, end))
          widget.itemBuilder(context, item),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: _page > 0 ? () => _changePage(_page - 1) : null,
                icon: const Icon(Icons.chevron_left),
                label: const Text('Anterior'),
              ),
              Text('Página ${_page + 1} de $pages'),
              OutlinedButton.icon(
                onPressed: _page + 1 < pages
                    ? () => _changePage(_page + 1)
                    : null,
                icon: const Icon(Icons.chevron_right),
                label: const Text('Siguiente'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
