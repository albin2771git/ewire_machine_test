import 'package:flutter/material.dart';
import 'package:ewire_machine_test/src/core/services/locator.dart';
import 'package:ewire_machine_test/src/core/services/hive_service.dart';

class ThemeProvider with ChangeNotifier {
  final HiveService _hiveService;
  ThemeMode _themeMode = ThemeMode.system;

  ThemeProvider({HiveService? hiveService})
      : _hiveService = hiveService ?? locator<HiveService>() {
    _loadFromHive();
  }

  ThemeMode get themeMode => _themeMode;

  /// Update the current theme mode and save it to Hive settings.
  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();

    try {
      await _hiveService.saveThemeMode(mode.name);
    } catch (e) {
      debugPrint('Error saving theme mode to Hive: $e');
    }
  }

  /// Helper to toggle between light and dark modes (excluding system).
  Future<void> toggleTheme(bool isDark) async {
    await setThemeMode(isDark ? ThemeMode.dark : ThemeMode.light);
  }

  /// Load the theme mode from Hive settings on initialization.
  void _loadFromHive() {
    try {
      final modeName = _hiveService.getThemeMode();
      // Find matching ThemeMode by name
      _themeMode = ThemeMode.values.firstWhere(
        (element) => element.name == modeName,
        orElse: () => ThemeMode.system,
      );
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading theme mode from Hive: $e');
    }
  }
}
