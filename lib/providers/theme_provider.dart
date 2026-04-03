import 'package:flutter/material.dart';
import '../db/preferences_service.dart';

class ThemeProvider with ChangeNotifier {
  // DÉPENDANCES
  final PreferencesService _prefs = PreferencesService();

  // ÉTAT
  bool _isDarkMode = false;

  // GETTERS
  bool get isDarkMode => _isDarkMode;
  
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  // MÉTHODES
  Future<void> loadTheme() async {
    _isDarkMode = await _prefs.getDarkMode();
    notifyListeners();
  }
  
  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    await _prefs.setDarkMode(_isDarkMode);
    notifyListeners();  // Reconstruit TOUTE l'app avec le nouveau thème
  }
  
  Future<void> setDarkMode() async {
    if (!_isDarkMode) {
      _isDarkMode = true;
      await _prefs.setDarkMode(true);
      notifyListeners();
    }
  }
  
  Future<void> setLightMode() async {
    if (_isDarkMode) {
      _isDarkMode = false;
      await _prefs.setDarkMode(false);
      notifyListeners();
    }
  }
}
