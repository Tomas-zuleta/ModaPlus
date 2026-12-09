import 'package:flutter/material.dart';

/// La fecha de compra no se utiliza como fecha de aprobación.
class OrderPickupNotice extends StatelessWidget {
  final String status;
  const OrderPickupNotice({super.key, required this.status});
  @override
  Widget build(BuildContext context) {
    if (status != 'APROBADA') return const SizedBox.shrink();
    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFE3F0E8),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.storefront_outlined, color: Color(0xFF286446), size: 24),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '¡Tu pedido está listo para recoger!',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF24563C),
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Ya puedes acercarte a la tienda para reclamarlo. Tienes un plazo máximo de 3 días desde la aprobación del pedido.',
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: Color(0xFF24563C),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
