import 'package:flutter/material.dart';
import '../../core/database/database_helper.dart';
import '../../core/security/hash_service.dart';

class SetPinScreen extends StatefulWidget {
  const SetPinScreen({super.key});

  @override
  State<SetPinScreen> createState() => _SetPinScreenState();
}

class _SetPinScreenState extends State<SetPinScreen> {
  final _pinController = TextEditingController();

  Future<void> _savePin() async {
    if (_pinController.text.length < 4) return;

    final hash = HashService.hashPin(_pinController.text);
    await DatabaseHelper.instance.savePin(hash);
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Set PIN'),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text('Create a 4-digit PIN'),
            TextField(
              controller: _pinController,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 4,
            ),
            ElevatedButton(onPressed: _savePin, child: const Text('Save PIN')),
          ],
        ),
      ),
    );
  }
}
