import 'package:flutter/material.dart';

import '../services/receipt_service.dart';
import '../widgets/receipt_picker.dart';
import '../widgets/primary_button.dart';
import '../utils/format.dart';

class PaymentSubmissionPage extends StatefulWidget {
  final int id;
  final bool layaway;
  final int? available;
  const PaymentSubmissionPage({
    super.key,
    required this.id,
    this.layaway = false,
    this.available,
  });
  @override
  State<PaymentSubmissionPage> createState() => _PaymentSubmissionPageState();
}

class _PaymentSubmissionPageState extends State<PaymentSubmissionPage> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  ReceiptFile? _receipt;
  bool _sending = false;
  bool _accepted = false;
  String? _error;
  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_sending || !_form.currentState!.validate()) return;
    if (_receipt == null || !_accepted) {
      setState(
        () => _error =
            'Adjunta el comprobante y confirma los datos para continuar.',
      );
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      if (widget.layaway) {
        await ReceiptService.instance.requestLayawayPayment(
          widget.id,
          int.parse(_amount.text.trim()),
          _receipt!,
        );
      } else {
        await ReceiptService.instance.resendSale(widget.id, _receipt!);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(
          () => _error = e is ReceiptException
              ? e.message
              : 'No pudimos enviar el comprobante.',
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_sending,
    child: Scaffold(
      appBar: AppBar(
        title: Text(
          widget.layaway ? 'Abonar a mi reserva' : 'Actualizar comprobante',
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDF3F0),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.receipt_long_outlined,
                        color: Color(0xFF286446),
                        size: 30,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.layaway
                            ? 'Un paso más cerca de tu prenda.'
                            : 'Envía de nuevo tu comprobante.',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.layaway
                            ? 'Reserva #${widget.id}'
                            : 'Pedido #${widget.id}',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  widget.layaway
                      ? '1. Realiza tu abono'
                      : '1. Revisa el motivo de rechazo',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  widget.layaway
                      ? 'Escanea el QR desde tu banco. Conserva el comprobante del valor que vas a registrar.'
                      : 'Adjunta un comprobante corregido que corresponda al pago de este pedido.',
                ),
                if (widget.layaway) ...[
                  const SizedBox(height: 16),
                  Image.asset('assets/images/qr-pago.png', height: 200),
                  const SizedBox(height: 20),
                ],
                Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (widget.layaway)
                        TextFormField(
                          controller: _amount,
                          enabled: !_sending,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Valor del abono (COP)',
                            prefixText: '\$ ',
                            helperText: widget.available == null
                                ? null
                                : 'Puedes abonar hasta ${formatCop(widget.available!)}',
                          ),
                          validator: (v) {
                            final value = int.tryParse((v ?? '').trim());
                            if (value == null || value <= 0) {
                              return 'Ingresa un valor en pesos, sin puntos ni comas.';
                            }
                            if (widget.available != null &&
                                value > widget.available!) {
                              return 'El valor supera el saldo disponible.';
                            }
                            return null;
                          },
                        ),
                      const SizedBox(height: 24),
                      Text(
                        '2. Adjunta el comprobante',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      ReceiptPicker(
                        enabled: !_sending,
                        onChanged: (file) => setState(() => _receipt = file),
                      ),
                      const SizedBox(height: 20),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        value: _accepted,
                        onChanged: _sending
                            ? null
                            : (v) => setState(() => _accepted = v ?? false),
                        title: const Text(
                          'Confirmo que el comprobante corresponde a mi pago.',
                          style: TextStyle(fontSize: 14),
                        ),
                      ),
                      if (_error != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Semantics(
                            liveRegion: true,
                            child: Text(
                              _error!,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 12),
                      PrimaryButton(
                        text: 'Enviar para revisión',
                        isLoading: _sending,
                        onPressed: _send,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'El pago quedará pendiente hasta que el administrador lo revise. El saldo se actualiza al aprobarse.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF526174),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
