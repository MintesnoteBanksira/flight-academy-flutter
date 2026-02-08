import 'package:flutter/material.dart';

/// Global theme provider instance
class ThemeProvider extends ChangeNotifier {
  static final ThemeProvider _instance = ThemeProvider._internal();
  
  factory ThemeProvider() => _instance;
  
  ThemeProvider._internal();
  
  ThemeMode _themeMode = ThemeMode.dark; // Default to dark (Concept 1)

  ThemeMode get themeMode => _themeMode;

  bool get isDark => _themeMode == ThemeMode.dark;

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  void setDarkMode() {
    _themeMode = ThemeMode.dark;
    notifyListeners();
  }

  void setLightMode() {
    _themeMode = ThemeMode.light;
    notifyListeners();
  }
}

/// Global instance for easy access
final themeProvider = ThemeProvider();
