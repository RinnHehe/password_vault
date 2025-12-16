import 'package:flutter/material.dart';
import '../../core/database/database_helper.dart';
import '../../core/security/hash_service.dart';

class ChangePinScreen extends StatefulWidget {
  const ChangePinScreen({super.key});

  @override
  State<ChangePinScreen> createState() => _ChangePinScreenState();
}

class _ChangePinScreenState extends State<ChangePinScreen> {
  final _oldPinController = TextEditingController();
  final _newPinController = TextEditingController();
  final _confirmPinController = TextEditingController();
  String? error;

  Future<void> _changePin() async {
    // Validate old PIN
    final savedHash = await DatabaseHelper.instance.getSavedPinHash();
    final oldHash = HashService.hashPin(_oldPinController.text);

    if (oldHash != savedHash) {
      setState(() => error = 'Wrong current PIN');
      return;
    }

    // Validate new PIN
    if (_newPinController.text.length < 4) {
      setState(() => error = 'PIN must be at least 4 digits');
      return;
    }

    if (_newPinController.text != _confirmPinController.text) {
      setState(() => error = 'PINs do not match');
      return;
    }

    // Update PIN
    final newHash = HashService.hashPin(_newPinController.text);
    await DatabaseHelper.instance.updatePin(newHash);

    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('PIN changed successfully')));
      Navigator.pop(context);
    }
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
              controller: _oldPinController,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 4,
              decoration: const InputDecoration(labelText: 'Current PIN'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _newPinController,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 4,
              decoration: const InputDecoration(labelText: 'New PIN'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _confirmPinController,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 4,
              decoration: const InputDecoration(labelText: 'Confirm New PIN'),
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(error!, style: const TextStyle(color: Colors.red)),
              ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _changePin,
              child: const Text('Change PIN'),
            ),
          ],
        ),
      ),
    );
  }
}
