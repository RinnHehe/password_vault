import 'package:flutter/material.dart';
import '../../core/database/database_helper.dart';
import '../../models/vault_item.dart';
import 'vault_form_screen.dart';
import 'vault_detail_screen.dart';
import '../settings/settings_screen.dart';

class VaultListScreen extends StatefulWidget {
  const VaultListScreen({super.key});

  @override
  State<VaultListScreen> createState() => _VaultListScreenState();
}

class _VaultListScreenState extends State<VaultListScreen>
    with WidgetsBindingObserver {
  List<VaultItem> items = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadItems();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      // App backgrounded: lock and return to PIN
      Navigator.pushReplacementNamed(context, '/');
    }
  }

  Future<void> _loadItems() async {
    final data = await DatabaseHelper.instance.getAllVaultItems();
    setState(() => items = data);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Password Vault'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: items.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.lock_outline, size: 64, color: Colors.grey),
                  SizedBox(height: 12),
                  Text('Your vault is empty', style: TextStyle(fontSize: 18)),
                  SizedBox(height: 4),
                  Text(
                    'Tap + to add your first account',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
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
