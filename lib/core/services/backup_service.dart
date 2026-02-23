import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../data/db/app_database.dart';

class BackupService {
  final AppDatabase _database;

  BackupService(this._database);

  Future<Directory> _backupDir() async {
    final dir = await getApplicationDocumentsDirectory();
    final backupDir =
        Directory('${dir.path}${Platform.pathSeparator}backups');
    if (!await backupDir.exists()) {
      await backupDir.create(recursive: true);
    }
    return backupDir;
  }

  Future<File> createBackup() async {
    final dbPath = await _database.databasePath();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final backupDir = await _backupDir();
    final backupPath =
        '${backupDir.path}${Platform.pathSeparator}ev_backup_$timestamp.db';
    return File(dbPath).copy(backupPath);
  }

  Future<List<File>> listBackups() async {
    final dir = await _backupDir();
    final files = dir.listSync().whereType<File>().toList();
    files.sort((a, b) => b.path.compareTo(a.path));
    return files;
  }

  Future<void> restoreBackup(File backupFile) async {
    final dbPath = await _database.databasePath();
    await _database.close();
    await backupFile.copy(dbPath);
  }
}
