import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/app_providers.dart';
import '../routes/app_routes.dart';
import '../widgets/app_scaffold.dart';

class PinLockScreen extends ConsumerStatefulWidget {
  const PinLockScreen({super.key});

  @override
  ConsumerState<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends ConsumerState<PinLockScreen> {
  final _pinController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _isSetup = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPin();
  }

  Future<void> _loadPin() async {
    final pin = await ref.read(securePinServiceProvider).getPin();
    setState(() {
      _isSetup = pin == null;
      _loading = false;
    });
  }

  Future<void> _handleSubmit() async {
    final service = ref.read(securePinServiceProvider);
    if (_isSetup) {
      if (_pinController.text.length != 4 ||
          _pinController.text != _confirmController.text) {
        _showMessage('PINs do not match');
        return;
      }
      await service.setPin(_pinController.text);
      if (mounted) {
        Navigator.of(context).pushReplacementNamed(AppRoutes.dashboard);
      }
      return;
    }
    final stored = await service.getPin();
    if (stored == _pinController.text) {
      if (mounted) {
        Navigator.of(context).pushReplacementNamed(AppRoutes.dashboard);
      }
    } else {
      _showMessage('Invalid PIN');
    }
  }

  Future<void> _confirmReset() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear all data?'),
        content: const Text('This will clear PIN and database.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(resetServiceProvider).clearAll();
      _pinController.clear();
      _confirmController.clear();
      if (mounted) {
        setState(() {
          _isSetup = true;
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    _pinController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const AppScaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return AppScaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lock, size: 64, color: Theme.of(context).primaryColor),
                const SizedBox(height: 16),
                Text(
                  _isSetup ? 'Set 4-Digit PIN' : 'Enter PIN',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _pinController,
                  textAlign: TextAlign.center,
                  maxLength: 4,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'PIN',
                    counterText: '',
                    border: OutlineInputBorder(),
                  ),
                ),
                if (_isSetup) ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: _confirmController,
                    textAlign: TextAlign.center,
                    maxLength: 4,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Confirm PIN',
                      counterText: '',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _handleSubmit,
                    child: Text(_isSetup ? 'Save PIN' : 'Unlock'),
                  ),
                ),
                if (!_isSetup) ...[
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _confirmReset,
                    child: const Text('Forgot PIN'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
