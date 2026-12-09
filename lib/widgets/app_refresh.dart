import 'package:flutter/material.dart';

/// El indicador dura hasta que termina la consulta; los errores no dejan
/// futuros sin manejar ni se anuncian como una recarga correcta.
class AppRefresh extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final Widget child;
  const AppRefresh({super.key, required this.onRefresh, required this.child});
  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: () async {
      try {
        await onRefresh();
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.maybeOf(context)?.showSnackBar(
            const SnackBar(
              content: Text(
                'No pudimos actualizar los datos. Revisa tu conexión y vuelve a intentar.',
              ),
            ),
          );
        }
      }
    },
    child: child,
  );
}

/// Permite deslizar incluso si no hay suficientes elementos o hay un error.
class RefreshableState extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final Widget child;
  const RefreshableState({
    super.key,
    required this.onRefresh,
    required this.child,
  });
  @override
  Widget build(BuildContext context) => AppRefresh(
    onRefresh: onRefresh,
    child: CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [SliverFillRemaining(hasScrollBody: false, child: child)],
    ),
  );
}
