import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/vault_item.dart';
import '../../core/database/database_helper.dart';
import '../../core/security/encryption_service.dart';
import 'vault_form_screen.dart';

class VaultDetailScreen extends StatefulWidget {
  final VaultItem item;
  const VaultDetailScreen({super.key, required this.item});

  @override
  State<VaultDetailScreen> createState() => _VaultDetailScreenState();
}

class _VaultDetailScreenState extends State<VaultDetailScreen> {
  // Default to showing decrypted password on entering detail
  bool showPassword = true;

  @override
  Widget build(BuildContext context) {
    String decryptedPassword;
    final stored = widget.item.passwordEncrypted.trim();

    try {
      // Decrypt stored password (handles enc: prefix if present)
      decryptedPassword = EncryptionService.decryptText(stored);
    } catch (_) {
      // Fallback: show stored value if decryption fails
      decryptedPassword = stored;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.item.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => VaultFormScreen(item: widget.item),
                ),
              );
              Navigator.pop(context);
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () async {
              await DatabaseHelper.instance.deleteVaultItem(widget.item.id!);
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
            Text('Username: ${widget.item.username ?? '-'}'),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(showPassword ? decryptedPassword : '••••••'),
                IconButton(
                  icon: Icon(
                    showPassword ? Icons.visibility_off : Icons.visibility,
                  ),
                  onPressed: () {
                    setState(() => showPassword = !showPassword);
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.copy),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: decryptedPassword));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Password copied')),
                    );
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
