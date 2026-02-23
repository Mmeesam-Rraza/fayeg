import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/providers/app_providers.dart';
import '../../core/providers/data_providers.dart';
import '../../core/providers/settings_providers.dart';
import '../../domain/entities/class_entity.dart';
import '../routes/app_routes.dart';
import '../widgets/app_scaffold.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _hodController = TextEditingController();
  final Map<int, TextEditingController> _tutorControllers = {};

  @override
  void dispose() {
    _hodController.dispose();
    for (final controller in _tutorControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _saveHod() async {
    await ref.read(hodNameProvider.notifier).update(_hodController.text.trim());
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('HOD name updated')),
      );
    }
  }

  Future<void> _updateTutor(int classId, String value) async {
    await ref.read(classRepositoryProvider).updateTutorName(classId, value);
    ref.invalidate(classesProvider);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tutor name updated')),
      );
    }
  }

  Future<void> _backupDatabase() async {
    final file = await ref.read(backupServiceProvider).createBackup();
    await Share.shareXFiles([XFile(file.path)], text: 'EV Database Backup');
  }

  Future<void> _restoreDatabase() async {
    final backups = await ref.read(backupServiceProvider).listBackups();
    if (backups.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No backups found')),
        );
      }
      return;
    }
    final selected = await showDialog<File>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Select backup to restore'),
        children: backups
            .map(
              (file) => SimpleDialogOption(
                onPressed: () => Navigator.of(context).pop(file),
                child: Text(file.path.split(Platform.pathSeparator).last),
              ),
            )
            .toList(),
      ),
    );
    if (selected != null) {
      await ref.read(backupServiceProvider).restoreBackup(selected);
      ref.invalidate(classesProvider);
      ref.invalidate(classStatsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Database restored')),
        );
      }
    }
  }

  Future<void> _resetAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset all data?'),
        content: const Text('This will clear database and PIN.'),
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
      ref.invalidate(classesProvider);
      ref.invalidate(classStatsProvider);
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.pin,
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hodName = ref.watch(hodNameProvider);
    final themeMode = ref.watch(themeModeProvider);
    final classesAsync = ref.watch(classesProvider);
    if (_hodController.text != hodName) {
      _hodController.text = hodName;
    }

    return AppScaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('Dark Theme'),
            value: themeMode == ThemeMode.dark,
            onChanged: (_) => ref.read(themeModeProvider.notifier).toggle(),
          ),
          const SizedBox(height: 12),
          Text('HOD Name', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          TextField(
            controller: _hodController,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              labelText: 'HOD Name',
            ),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _saveHod,
            child: const Text('Save HOD Name'),
          ),
          const SizedBox(height: 16),
          Text('Tutor Names', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          classesAsync.when(
            data: (classes) => Column(
              children: classes.map((c) => _tutorField(c)).toList(),
            ),
            error: (_, __) => const Text('Failed to load classes'),
            loading: () => const LinearProgressIndicator(),
          ),
          const SizedBox(height: 16),
          Text('Database', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: _backupDatabase,
            icon: const Icon(Icons.backup),
            label: const Text('Backup Database'),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: _restoreDatabase,
            icon: const Icon(Icons.restore),
            label: const Text('Restore Database'),
          ),
          const SizedBox(height: 16),
          Text('System', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _resetAll,
            child: const Text('Reset All Data'),
          ),
          const SizedBox(height: 16),
          ListTile(
            title: const Text('About App'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.about),
          ),
        ],
      ),
    );
  }

  Widget _tutorField(ClassEntity c) {
    final controller = _tutorControllers.putIfAbsent(
      c.id,
      () => TextEditingController(text: c.tutorName),
    );
    if (controller.text != c.tutorName) {
      controller.text = c.tutorName;
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: '${c.name} Tutor',
          border: const OutlineInputBorder(),
        ),
        onSubmitted: (value) => _updateTutor(c.id, value.trim()),
      ),
    );
  }
}
