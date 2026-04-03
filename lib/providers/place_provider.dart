import 'package:flutter/material.dart';
import '../models/city.dart';
import '../models/place.dart';
import '../models/comment.dart';
import '../models/weather.dart';
import '../db/database_helper.dart';
import '../api/place_api_service.dart';
import '../api/weather_api_service.dart';
import '../models/city.dart';

class PlaceProvider with ChangeNotifier {
  // DÉPENDANCES
  final DatabaseHelper _db = DatabaseHelper.instance;
  final PlaceApiService _placeApi = PlaceApiService();

  // ÉTAT
  List<Place> _places = [];
  
  List<Place> _apiPlaces = [];
  
  bool _showApiPlaces = false;
  
  Place? _selectedPlace;
  
  List<Comment> _comments = [];
  
  List<Place> _searchResults = [];
  
  int? _currentCityId;

  int? get currentCityId => _currentCityId;
  
  bool _isLoading = false;
  
  String? _errorMessage;

  // GETTERS
  List<Place> get places => _places;
  List<Place> get apiPlaces => _apiPlaces;
  bool get showApiPlaces => _showApiPlaces;
  Place? get selectedPlace => _selectedPlace;
  List<Comment> get comments => _comments;
  List<Place> get searchResults => _searchResults;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  
  List<Place> get favoritePlaces => _places.where((p) => p.isFavorite).toList();

  // MÉTHODES DE CHARGEMENT
  Future<void> loadPlaces(int cityId) async {
    _currentCityId = cityId;
    _places = [];
    _apiPlaces = []; // Vider aussi le cache API
    _showApiPlaces = false; // Masquer les lieux API quand on charge normalement
    _isLoading = true;
    notifyListeners();
    
    try {
      _places = await _db.getPlacesByCity(cityId);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Erreur lors du chargement des lieux: $e';
      _places = [];
    }
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadAndSeedPlacesIfEmpty(City city) async {
    await loadPlaces(city.id!);

    if (_places.isNotEmpty) return;

    _isLoading = true;
    notifyListeners();

    const seedCategories = [
      PlaceCategory.park,
      PlaceCategory.museum,
      PlaceCategory.monument,
      PlaceCategory.restaurant,
      PlaceCategory.cafe,
    ];

    try {
      for (final category in seedCategories) {
        final apiPlaces = await _placeApi.searchPlacesNearby(
          category,
          city.latitude,
          city.longitude,
          radiusKm: 6,
        );

        for (final apiPlace in apiPlaces) {
          final placeForCity = apiPlace.copyWith(cityId: city.id!);

          final alreadyExists = _places.any((p) =>
              p.title.toLowerCase() == placeForCity.title.toLowerCase() &&
              (p.latitude - placeForCity.latitude).abs() < 0.0005 &&
              (p.longitude - placeForCity.longitude).abs() < 0.0005);

          if (alreadyExists) continue;

          final newId = await _db.insertPlace(placeForCity);
          _places.add(placeForCity.copyWith(id: newId));
        }
      }

      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Erreur lors du pré-remplissage: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadPlacesWithApi(City city) async {
    _currentCityId = city.id;
    _isLoading = true;
    notifyListeners();

    try {
      List<Place> dbPlaces = await _db.getPlacesByCity(city.id!);

      List<Place> apiPlaces = [];
      const categories = [
        PlaceCategory.park,
        PlaceCategory.museum,
        PlaceCategory.monument,
        PlaceCategory.restaurant,
        PlaceCategory.cafe,
      ];

      for (final category in categories) {
        try {
          final places = await _placeApi.searchPlacesNearby(
            category,
            city.latitude,
            city.longitude,
            radiusKm: 6,
          );
          
          for (final place in places) {
            final placeWithCity = place.copyWith(cityId: city.id!);
            
            final exists = dbPlaces.any((p) =>
                p.title.toLowerCase() == placeWithCity.title.toLowerCase() &&
                (p.latitude - placeWithCity.latitude).abs() < 0.0005 &&
                (p.longitude - placeWithCity.longitude).abs() < 0.0005);
            
            if (!exists) {
              apiPlaces.add(placeWithCity);
            }
          }
        } catch (e) {
        }
      }

      _places = [...dbPlaces, ...apiPlaces];
      _errorMessage = null;
      
    } catch (e) {
      _errorMessage = 'Erreur lors du chargement: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadPlacesFromApiOnly(City city) async {
    _currentCityId = city.id;
    _isLoading = true;
    notifyListeners();

    try {
      List<Place> apiPlaces = [];
      const categories = [
        PlaceCategory.park,
        PlaceCategory.museum,
        PlaceCategory.monument,
        PlaceCategory.restaurant,
        PlaceCategory.cafe,
      ];

      for (final category in categories) {
        try {
          final places = await _placeApi.searchPlacesNearby(
            category,
            city.latitude,
            city.longitude,
            radiusKm: 6,
          );
          
          for (final place in places) {
            final placeWithCity = place.copyWith(cityId: city.id!);
            apiPlaces.add(placeWithCity);
          }
          
        } catch (e) {
        }
      }

      _apiPlaces = apiPlaces;
      _showApiPlaces = false;  // Masqué par défaut, l'utilisateur clique pour afficher
      _errorMessage = null;
      
    } catch (e) {
      _errorMessage = 'Erreur lors du chargement API: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  void toggleApiPlaces() {
    _showApiPlaces = !_showApiPlaces;
    notifyListeners();
  }
  
  Future<void> selectPlace(Place place) async {
    _selectedPlace = place;
    notifyListeners();
    
    if (place.id != null) {
      await loadComments(place.id!);
    } else {
      // Lieu API : pas de commentaires
      _comments = [];
    }
  }
  
  void clearSelectedPlace() {
    _selectedPlace = null;
    _comments = [];
    notifyListeners();
  }

  // MÉTHODES DE RECHERCHE (API)
  Future<void> searchPlacesNearby({
    required double latitude,
    required double longitude,
    required int cityId,
    PlaceCategory? category,
  }) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      if (category != null) {
        _searchResults = await _placeApi.searchPlacesNearby(
          category,
          latitude,
          longitude,
        );
      } else {
        _searchResults = [];
      }
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Erreur lors de la recherche: $e';
      _searchResults = [];
    }
    
    _isLoading = false;
    notifyListeners();
  }
  
  Future<void> searchPlaceByName({
    required String placeName,
    required String cityName,
    required int cityId,
  }) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _searchResults = _places.where(
        (place) => place.title.toLowerCase().contains(placeName.toLowerCase()),
      ).toList();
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

  // MÉTHODES CRUD POUR LES LIEUX
  Future<void> addPlace(Place place) async {
    try {
      // Insérer en base de données
      final id = await _db.insertPlace(place);
      
      final newPlace = place.copyWith(id: id);
      _places.add(newPlace);
      
      notifyListeners();  // Notifier les widgets
    } catch (e) {
      _errorMessage = 'Erreur lors de l\'ajout: $e';
      notifyListeners();
    }
  }
  
  Future<void> savePlace(Place place) async {
    await addPlace(place);
    
    // Retirer des résultats de recherche
    _searchResults.removeWhere((p) => p.title == place.title);
    notifyListeners();
  }
  
  Future<void> updatePlace(Place place) async {
    try {
      await _db.updatePlace(place);
      
      // Mettre à jour dans la liste locale
      final index = _places.indexWhere((p) => p.id == place.id);
      if (index != -1) {
        _places[index] = place;
      }
      
      if (_selectedPlace?.id == place.id) {
        _selectedPlace = place;
      }
      
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Erreur lors de la mise à jour: $e';
      notifyListeners();
    }
  }
  
  Future<void> deletePlace(int placeId) async {
    try {
      await _db.deletePlace(placeId);
      
      // Retirer de la liste locale
      _places.removeWhere((p) => p.id == placeId);
      
      if (_selectedPlace?.id == placeId) {
        _selectedPlace = null;
        _comments = [];
      }
      
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Erreur lors de la suppression: $e';
      notifyListeners();
    }
  }
  
  Future<void> toggleFavorite(Place place) async {
    if (place.id == null) {
      final newPlace = place.copyWith(isFavorite: true);
      await addPlace(newPlace);
    } else {
      // Lieu BDD : toggle favori
      final updatedPlace = place.copyWith(isFavorite: !place.isFavorite);
      await updatePlace(updatedPlace);
    }
  }

  // MÉTHODES POUR LES COMMENTAIRES
  Future<void> loadComments(int placeId) async {
    try {
      _comments = await _db.getCommentsByPlace(placeId);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Erreur lors du chargement des commentaires: $e';
      _comments = [];
      notifyListeners();
    }
  }
  
  Future<void> addComment(Comment comment) async {
    try {
      final id = await _db.insertComment(comment);
      final newComment = comment.copyWith(id: id);
      _comments.insert(0, newComment);  // Ajouter au début (plus récent)
      
      // Recalculer la note moyenne du lieu
      await _updatePlaceRating(comment.placeId);
      
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Erreur lors de l\'ajout du commentaire: $e';
      notifyListeners();
    }
  }
  
  Future<void> deleteComment(int commentId, int placeId) async {
    try {
      await _db.deleteComment(commentId);
      _comments.removeWhere((c) => c.id == commentId);
      
      // Recalculer la note moyenne
      await _updatePlaceRating(placeId);
      
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Erreur lors de la suppression: $e';
      notifyListeners();
    }
  }
  
  Future<void> _updatePlaceRating(int placeId) async {
    final placeComments = await _db.getCommentsByPlace(placeId);
    
    if (placeComments.isEmpty) return;
    
    // Calculer la moyenne des notes
    double sum = 0;
    int count = 0;
    for (var comment in placeComments) {
      if (comment.rating != null) {
        sum += comment.rating!;
        count++;
      }
    }
    
    if (count > 0) {
      final averageRating = sum / count;
      
      // Mettre à jour le lieu
      final place = await _db.getPlaceById(placeId);
      if (place != null) {
        await updatePlace(place.copyWith(rating: averageRating));
      }
    }
  }
}
