import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

import '../../data/db/app_database.dart';
import 'secure_pin_service.dart';

class ResetService {
  final AppDatabase _database;
  final SecurePinService _pinService;

  ResetService(this._database, this._pinService);

  Future<void> clearAll() async {
    final dbPath = await _database.databasePath();
    await _database.close();
    final file = File(dbPath);
    if (await file.exists()) {
      await file.delete();
    }
    await _pinService.clearPin();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
