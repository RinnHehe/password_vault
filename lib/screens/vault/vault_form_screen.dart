import 'package:flutter/material.dart';
import '../../core/database/database_helper.dart';
import '../../core/security/encryption_service.dart';
import '../../models/vault_item.dart';

class VaultFormScreen extends StatefulWidget {
  final VaultItem? item;
  const VaultFormScreen({super.key, this.item});

  @override
  State<VaultFormScreen> createState() => _VaultFormScreenState();
}

class _VaultFormScreenState extends State<VaultFormScreen> {
  final titleCtrl = TextEditingController();
  final userCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.item != null) {
      titleCtrl.text = widget.item!.title;
      userCtrl.text = widget.item!.username ?? '';
      // Decrypt password for display in form
      try {
        passCtrl.text = EncryptionService.decryptText(
          widget.item!.passwordEncrypted,
        );
      } catch (e) {
        // Fallback if password is not encrypted (old data)
        passCtrl.text = widget.item!.passwordEncrypted;
      }
    }
  }

  Future<void> _save() async {
    try {
      final encryptedPassword = EncryptionService.encryptText(passCtrl.text);

      final item = VaultItem(
        id: widget.item?.id,
        title: titleCtrl.text,
        username: userCtrl.text,
        passwordEncrypted: encryptedPassword,
        createdAt: DateTime.now().toIso8601String(),
      );

      if (widget.item == null) {
        await DatabaseHelper.instance.insertVaultItem(item);
      } else {
        await DatabaseHelper.instance.updateVaultItem(item);
      }
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Failed to save data')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vault Item')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              controller: userCtrl,
              decoration: const InputDecoration(labelText: 'Username'),
            ),
            TextField(
              controller: passCtrl,
              decoration: const InputDecoration(labelText: 'Password'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
