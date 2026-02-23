import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  @override
  Future<String> getHodName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.hodKey) ?? AppConstants.defaultHodName;
  }

  @override
  Future<void> setHodName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.hodKey, name);
  }

  @override
  Future<bool> isDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(AppConstants.themeKey) ?? false;
  }

  @override
  Future<void> setDarkMode(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.themeKey, enabled);
  }
}
