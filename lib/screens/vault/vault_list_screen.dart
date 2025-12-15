import 'package:flutter/material.dart';
import '../../core/database/database_helper.dart';
import '../../models/vault_item.dart';
import 'vault_form_screen.dart';
import 'vault_detail_screen.dart';

class VaultListScreen extends StatefulWidget {
  const VaultListScreen({super.key});

  @override
  State<VaultListScreen> createState() => _VaultListScreenState();
}

class _VaultListScreenState extends State<VaultListScreen> {
  List<VaultItem> items = [];

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    final data = await DatabaseHelper.instance.getAllVaultItems();
    setState(() => items = data);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Password Vault')),
      body: items.isEmpty
          ? const Center(child: Text('Vault is empty'))
          : ListView.builder(
              itemCount: items.length,
              itemBuilder: (_, i) {
                final item = items[i];
                return ListTile(
                  leading: const Icon(Icons.lock),
                  title: Text(item.title),
                  subtitle: Text(item.username ?? ''),
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => VaultDetailScreen(item: item),
                      ),
                    );
                    _loadItems();
                  },
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const VaultFormScreen()),
          );
          _loadItems();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
