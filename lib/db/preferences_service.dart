import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  // CLÉS DE STOCKAGE
  
  static const String _keyDarkMode = 'dark_mode';
  
  static const String _keyLastCityId = 'last_city_id';
  
  static const String _keyLastCityName = 'last_city_name';
  
  static const String _keyRecentSearches = 'recent_searches';

  // THÈME (Mode sombre / clair)
  Future<void> setDarkMode(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyDarkMode, isDark);
  }

  Future<bool> getDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyDarkMode) ?? false;
  }

  // DERNIÈRE VILLE SÉLECTIONNÉE
  Future<void> setLastCity(int cityId, String cityName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyLastCityId, cityId);
    await prefs.setString(_keyLastCityName, cityName);
  }

  Future<int?> getLastCityId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyLastCityId);
  }

  Future<String?> getLastCityName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyLastCityName);
  }

  // HISTORIQUE DES RECHERCHES
  Future<void> setRecentSearches(List<String> searches) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keyRecentSearches, searches);
  }

  Future<List<String>> getRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_keyRecentSearches) ?? [];
  }

  Future<void> addRecentSearch(String search) async {
    // Récupérer les recherches existantes
    List<String> searches = await getRecentSearches();
    
    searches.remove(search);
    
    searches.insert(0, search);
    
    if (searches.length > 10) {
      searches = searches.sublist(0, 10);
    }
    
    // Sauvegarder
    await setRecentSearches(searches);
  }

  Future<void> clearRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyRecentSearches);
  }

  // RÉINITIALISATION
  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
