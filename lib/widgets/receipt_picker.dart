import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../services/receipt_service.dart';

class ReceiptPicker extends StatefulWidget {
  final ValueChanged<ReceiptFile?> onChanged;
  final bool enabled;
  const ReceiptPicker({
    super.key,
    required this.onChanged,
    this.enabled = true,
  });
  @override
  State<ReceiptPicker> createState() => _ReceiptPickerState();
}

class _ReceiptPickerState extends State<ReceiptPicker> {
  ReceiptFile? _file;
  String? _error;
  bool _picking = false;
  Future<void> _pick() async {
    if (_picking || !widget.enabled) return;
    setState(() => _picking = true);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
        withData: true,
      );
      if (!mounted || result == null) return;
      final selected = result.files.single;
      if (selected.bytes == null) {
        throw const FormatException(
          'No pudimos leer el archivo. Selecciónalo de nuevo.',
        );
      }
      final file = ReceiptFile(name: selected.name, bytes: selected.bytes!);
      setState(() {
        _file = file;
        _error = null;
      });
      widget.onChanged(file);
    } catch (e) {
      if (mounted) {
        _file = null;
        widget.onChanged(null);
        setState(
          () => _error = e is FormatException
              ? e.message
              : 'No pudimos abrir el archivo. Intenta de nuevo.',
        );
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      OutlinedButton.icon(
        onPressed: widget.enabled && !_picking ? _pick : null,
        icon: Icon(
          _file == null ? Icons.upload_file_outlined : Icons.task_alt_rounded,
        ),
        label: Text(
          _picking
              ? 'Abriendo archivos…'
              : _file == null
              ? 'Adjuntar comprobante'
              : 'Cambiar comprobante',
        ),
      ),
      const SizedBox(height: 8),
      Text(
        _file?.name ?? 'PNG, JPG o PDF · Máximo 1 MB',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      if (_file != null && _file!.mimeType != 'application/pdf')
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.memory(
              _file!.bytes,
              height: 160,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) =>
                  const Text('Vista previa no disponible'),
            ),
          ),
        ),
      if (_error != null)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
    ],
  );
}
