import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/vault_item.dart';
import '../../core/database/database_helper.dart';
import 'vault_form_screen.dart';

class VaultDetailScreen extends StatelessWidget {
  final VaultItem item;
  const VaultDetailScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(item.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => VaultFormScreen(item: item)),
              );
              if (!mounted) return;
              Navigator.pop(context);
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () async {
              await DatabaseHelper.instance.deleteVaultItem(item.id!);
              if (!mounted) return;
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Username: ${item.username ?? '-'}'),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text('Password: ••••••'),
                IconButton(
                  icon: const Icon(Icons.copy),
                  onPressed: () {
                    Clipboard.setData(
                      ClipboardData(text: item.passwordEncrypted),
                    );
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(const SnackBar(content: Text('Copied')));
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
