import 'package:flutter/material.dart';
import '../models/city.dart';
import '../models/place.dart';
import '../models/comment.dart';
import '../models/weather.dart';
import '../db/database_helper.dart';
import '../db/preferences_service.dart';
import '../api/place_api_service.dart';
import '../api/weather_api_service.dart';

class CityProvider with ChangeNotifier {
  // DÉPENDANCES
  final DatabaseHelper _db = DatabaseHelper.instance;
  
  final PreferencesService _prefs = PreferencesService();
  
  final PlaceApiService _placeApi = PlaceApiService();
  
  final WeatherApiService _weatherApi = WeatherApiService();

  // ÉTAT (les données)
  List<City> _cities = [];
  
  City? _selectedCity;
  
  Weather? _currentWeather;
  
  List<City> _searchResults = [];

  List<String> _recentSearches = [];
  
  bool _isLoading = false;
  
  String? _errorMessage;

  List<City> get cities => _cities;
  
  City? get selectedCity => _selectedCity;
  
  Weather? get currentWeather => _currentWeather;
  
  List<City> get searchResults => _searchResults;
  
  bool get isLoading => _isLoading;
  
  String? get errorMessage => _errorMessage;
  
  List<City> get favoriteCities => _cities.where((c) => c.isFavorite).toList();

  List<String> get recentSearches => _recentSearches.take(3).toList();

  // MÉTHODES DE CHARGEMENT
  Future<void> loadCities() async {
    _isLoading = true;
    notifyListeners();  // Informe les widgets que le chargement commence
    
    try {
      // Charger les villes depuis SQLite
      _cities = await _db.getAllCities();
      
      final lastCityId = await _prefs.getLastCityId();
      if (lastCityId != null) {
        _selectedCity = await _db.getCityById(lastCityId);
        
        // Charger la météo de cette ville
        if (_selectedCity != null) {
          await _loadWeather();
        }
      }

      _recentSearches = await _prefs.getRecentSearches();
      
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Erreur lors du chargement des villes: $e';
    }
    
    _isLoading = false;
    notifyListeners();  // Informe les widgets que le chargement est terminé
  }

  // MÉTHODES DE RECHERCHE
  Future<void> searchCities(String query) async {
    if (query.isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }
    
    _isLoading = true;
    notifyListeners();
    
    try {
      // Appeler l'API Nominatim
      _searchResults = await _placeApi.searchCities(query);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Erreur lors de la recherche: $e';
      _searchResults = [];
    }
    
    _isLoading = false;
    notifyListeners();
  }
  
  void clearSearchResults() {
    _searchResults = [];
    notifyListeners();
  }

  // MÉTHODES DE SÉLECTION
  Future<void> selectCity(City city) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      City? existingCity;
      try {
        existingCity = _cities.firstWhere(
          (c) => c.name.toLowerCase() == city.name.toLowerCase(),
        );
      } catch (e) {
        existingCity = city;
      }
      
      if (existingCity.id == null) {
        final id = await _db.insertCity(existingCity);
        existingCity = existingCity.copyWith(id: id);
        _cities.add(existingCity);
      }
      
      _selectedCity = existingCity;
      
      // Sauvegarder dans les préférences
      await _prefs.setLastCity(existingCity.id!, existingCity.name);
      
      // Ajouter à l'historique de recherche
      await _prefs.addRecentSearch(existingCity.name);
      _recentSearches = await _prefs.getRecentSearches();
      
      // Charger la météo
      await _loadWeather();
      // Effacer les résultats de recherche
      _searchResults = [];
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Erreur lors de la sélection: $e';
    }
    
    _isLoading = false;
    notifyListeners();
  }

  // MÉTHODES MÉTÉO
  Future<void> _loadWeather() async {
    if (_selectedCity == null) return;
    
    try {
      _currentWeather = await _weatherApi.getWeatherByCoordinates(
        _selectedCity!.latitude,
        _selectedCity!.longitude,
      );
    } catch (e) {
      _currentWeather = null;
    }
  }
  
  Future<void> refreshWeather() async {
    await _loadWeather();
    notifyListeners();
  }

  // MÉTHODES FAVORIS
  Future<void> toggleFavorite(City city) async {
    try {
      final updatedCity = city.copyWith(isFavorite: !city.isFavorite);
      
      // Mettre à jour en base
      await _db.updateCity(updatedCity);
      
      // Mettre à jour la liste locale
      final index = _cities.indexWhere((c) => c.id == city.id);
      if (index != -1) {
        _cities[index] = updatedCity;
      }
      
      if (_selectedCity?.id == city.id) {
        _selectedCity = updatedCity;
      }
      
      notifyListeners();  // Notifier les widgets du changement
    } catch (e) {
      _errorMessage = 'Erreur lors de la mise à jour des favoris: $e';
      notifyListeners();
    }
  }

  // MÉTHODES CRUD
  Future<void> deleteCity(City city) async {
    try {
      await _db.deleteCity(city.id!);
      _cities.removeWhere((c) => c.id == city.id);
      
      if (_selectedCity?.id == city.id) {
        _selectedCity = null;
        _currentWeather = null;
      }
      
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Erreur lors de la suppression: $e';
      notifyListeners();
    }
  }

  // MÉTHODES DE MAINTENANCE
  Future<void> clearSearchHistory() async {
    try {
      await _prefs.clearRecentSearches();
      _recentSearches.clear();
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Erreur lors du vidage de l\'historique: $e';
      notifyListeners();
    }
  }

  Future<void> togglePinned(City city) async {
    try {
      for (var c in _cities) {
        if (c.isPinned && c.id != city.id) {
          final updated = c.copyWith(isPinned: false);
          await _db.updateCity(updated);
        }
      }
      
      // Toggle cette ville
      final updated = city.copyWith(isPinned: !city.isPinned);
      await _db.updateCity(updated);
      
      // Recharger la liste
      await loadCities();
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Erreur lors de l\'épinglage: $e';
      notifyListeners();
    }
  }

  Future<City?> getPinnedCity() async {
    await loadCities();
    try {
      return _cities.firstWhere((c) => c.isPinned);
    } catch (e) {
      return null;
    }
  }

  Future<void> clearDatabase() async {
    try {
      await _db.clearAll();
      _cities.clear();
      _selectedCity = null;
      _currentWeather = null;
      _recentSearches.clear();
      _searchResults.clear();
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Erreur lors du vidage de la base de données: $e';
      notifyListeners();
    }
  }
}
