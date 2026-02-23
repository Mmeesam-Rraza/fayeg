abstract class SettingsRepository {
  Future<String> getHodName();
  Future<void> setHodName(String name);
  Future<bool> isDarkMode();
  Future<void> setDarkMode(bool enabled);
}
