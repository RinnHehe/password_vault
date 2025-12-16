import 'package:flutter/material.dart';
import '../../core/database/database_helper.dart';
import '../../core/security/hash_service.dart';
import '../lock/set_pin_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.lock_reset),
            title: const Text('Change PIN'),
            subtitle: const Text('Update your master PIN'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ChangePinScreen()),
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.delete_forever, color: Colors.red),
            title: const Text(
              'Reset Vault',
              style: TextStyle(color: Colors.red),
            ),
            subtitle: const Text('Delete all data permanently'),
            onTap: () => _showResetConfirmation(context),
          ),
        ],
      ),
    );
  }

  Future<void> _showResetConfirmation(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Vault?'),
        content: const Text(
          'This will permanently delete ALL your passwords and reset your PIN. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      await DatabaseHelper.instance.resetVault();
      if (context.mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const SetPinScreen()),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vault reset successfully')),
        );
      }
    }
  }
}

class ChangePinScreen extends StatefulWidget {
  const ChangePinScreen({super.key});

  @override
  State<ChangePinScreen> createState() => _ChangePinScreenState();
}

class _ChangePinScreenState extends State<ChangePinScreen> {
  final oldCtrl = TextEditingController();
  final newCtrl = TextEditingController();
  String? error;

  Future<void> _changePin() async {
    final savedHash = await DatabaseHelper.instance.getSavedPinHash();
    final oldHash = HashService.hashPin(oldCtrl.text);

    if (oldHash != savedHash) {
      setState(() => error = 'Old PIN incorrect');
      return;
    }

    if (newCtrl.text.length < 4) return;

    final newHash = HashService.hashPin(newCtrl.text);
    await DatabaseHelper.instance.updatePin(newHash);
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Change PIN')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: oldCtrl,
              obscureText: true,
              maxLength: 4,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Old PIN'),
            ),
            TextField(
              controller: newCtrl,
              obscureText: true,
              maxLength: 4,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'New PIN'),
            ),
            if (error != null)
              Text(error!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _changePin,
              child: const Text('Update PIN'),
            ),
          ],
        ),
      ),
    );
  }
}
