import 'package:flutter/material.dart';
import '../core/database/database_helper.dart';
import '../models/vault_item.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  List<VaultItem> vaultItems = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadData();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      Navigator.pushReplacementNamed(context, '/');
    }
  }

  Future<void> _loadData() async {
    final db = DatabaseHelper.instance;

    // 🔹 INSERT dummy data jika DB masih kosong
    final existingItems = await db.getAllVaultItems();
    if (existingItems.isEmpty) {
      await db.insertVaultItem(
        VaultItem(
          title: 'Gmail',
          username: 'user@gmail.com',
          passwordEncrypted: 'dummy_password',
          notes: 'Personal email',
          createdAt: DateTime.now().toIso8601String(),
        ),
      );
    }

    final items = await db.getAllVaultItems();
    setState(() {
      vaultItems = items;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Password Vault')),
      body: vaultItems.isEmpty
          ? const Center(child: Text('Vault is empty'))
          : ListView.builder(
              itemCount: vaultItems.length,
              itemBuilder: (context, index) {
                final item = vaultItems[index];
                return ListTile(
                  leading: const Icon(Icons.lock),
                  title: Text(item.title),
                  subtitle: Text(item.username ?? ''),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(Icons.add),
      ),
    );
  }
}
