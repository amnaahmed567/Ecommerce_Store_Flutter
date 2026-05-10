// providers/theme_provider.dart

import 'package:flutter/material.dart';
import '../services/local_storage_service.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;

  ThemeMode get themeMode => _themeMode;
  bool get isDark => _themeMode == ThemeMode.dark;

  ThemeProvider() {
    _loadTheme();
  }

  void toggleTheme() {
    _themeMode = isDark ? ThemeMode.light : ThemeMode.dark;
    LocalStorageService.saveThemeMode(isDark);
    notifyListeners();
  }

  void _loadTheme() {
    try {
      final isDark = LocalStorageService.loadThemeMode();
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    } catch (_) {}
  }
}
