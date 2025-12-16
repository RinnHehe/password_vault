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
  // Default to hiding password for security (user must tap eye icon to show)
  bool showPassword = false;

  // Auto-hide password after 5 seconds for extra security
  void _showTemporarily() {
    setState(() => showPassword = true);
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) setState(() => showPassword = false);
    });
  }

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
              if (!context.mounted) return;
              Navigator.pop(context);
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Delete item?'),
                  content: const Text('This action cannot be undone.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                await DatabaseHelper.instance.deleteVaultItem(widget.item.id!);
                if (!context.mounted) return;
                Navigator.pop(context);
              }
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
                Expanded(
                  child: Text(
                    showPassword ? decryptedPassword : '••••••••',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    showPassword ? Icons.visibility_off : Icons.visibility,
                  ),
                  onPressed: _showTemporarily,
                ),
                IconButton(
                  icon: const Icon(Icons.copy),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: decryptedPassword));
                    // Auto-clear clipboard after 30 seconds for security
                    Future.delayed(const Duration(seconds: 30), () {
                      Clipboard.setData(const ClipboardData(text: ''));
                    });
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
