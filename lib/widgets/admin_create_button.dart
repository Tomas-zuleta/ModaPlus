import 'package:flutter/material.dart';

import '../services/admin_permissions.dart';
import '../pages/transaction_entry_page.dart';

class AdminCreateButton extends StatefulWidget {
  final String module;
  final String label;
  final Future<void> Function() onSaved;
  const AdminCreateButton({
    super.key,
    required this.module,
    required this.label,
    required this.onSaved,
  });
  @override
  State<AdminCreateButton> createState() => _AdminCreateButtonState();
}

class _AdminCreateButtonState extends State<AdminCreateButton> {
  late final _permission = AdminPermissions.instance.can(
    widget.module,
    'create',
  );
  @override
  Widget build(BuildContext context) => FutureBuilder<bool>(
    future: _permission,
    builder: (context, snapshot) => snapshot.data != true
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: FilledButton.icon(
              icon: const Icon(Icons.add),
              label: Text(widget.label),
              onPressed: () async {
                final saved = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TransactionEntryPage(module: widget.module),
                  ),
                );
                if (saved == true && mounted) await widget.onSaved();
              },
            ),
          ),
  );
}
