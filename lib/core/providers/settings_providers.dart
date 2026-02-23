import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/settings_repository.dart';
import 'app_providers.dart';

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  final SettingsRepository _repository;

  ThemeModeNotifier(this._repository) : super(ThemeMode.light);

  Future<void> load() async {
    final isDark = await _repository.isDarkMode();
    state = isDark ? ThemeMode.dark : ThemeMode.light;
  }

  Future<void> toggle() async {
    final next = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    state = next;
    await _repository.setDarkMode(next == ThemeMode.dark);
  }
}

final themeModeProvider =
    StateNotifierProvider<ThemeModeNotifier, ThemeMode>(
  (ref) => ThemeModeNotifier(ref.read(settingsRepositoryProvider)),
);

class HodNameNotifier extends StateNotifier<String> {
  final SettingsRepository _repository;

  HodNameNotifier(this._repository) : super('');

  Future<void> load() async {
    state = await _repository.getHodName();
  }

  Future<void> update(String name) async {
    state = name;
    await _repository.setHodName(name);
  }
}

final hodNameProvider = StateNotifierProvider<HodNameNotifier, String>(
  (ref) => HodNameNotifier(ref.read(settingsRepositoryProvider)),
);
