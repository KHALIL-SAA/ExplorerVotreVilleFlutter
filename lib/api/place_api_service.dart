import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import '../models/city.dart';
import '../models/place.dart';
import '../models/comment.dart';
import '../models/weather.dart';

class PlaceApiService {
  // CONFIGURATION
  static const String _nominatimUrl = 'https://nominatim.openstreetmap.org';
  
  static const String _overpassUrl = 'https://overpass-api.de/api/interpreter';
  
  static const Map<String, String> _headers = {
    'User-Agent': 'ExplorezVotreVille/1.0 (Flutter App)',
    'Accept': 'application/json',
  };

  // RECHERCHE DE VILLES
  Future<List<City>> searchCities(String query) async {
    try {
      // Construire l'URL de recherche
      // format=json : pour recevoir du JSON
      // limit=5 : maximum 5 résultats
      final String url = '$_nominatimUrl/search?q=$query&format=json&addressdetails=1&limit=5&featuretype=city';
      
      final response = await http.get(
        Uri.parse(url),
        headers: _headers,
      );
      
      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        
        if (jsonData.isEmpty) {
          return await _searchCitiesFallback(query);
        }
        
        List<City> cities = [];
        for (var item in jsonData) {
          cities.add(_cityFromNominatim(item));
        }
        
        return cities;
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }
  
  Future<List<City>> _searchCitiesFallback(String query) async {
    try {
      final String url = '$_nominatimUrl/search?q=$query&format=json&addressdetails=1&limit=5';
      
      final response = await http.get(
        Uri.parse(url),
        headers: _headers,
      );
      
      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        
        List<City> cities = [];
        for (var item in jsonData) {
          cities.add(_cityFromNominatim(item));
        }
        
        return cities;
      }
      return [];
    } catch (e) {
      return [];
    }
  }
  
  City _cityFromNominatim(Map<String, dynamic> json) {
    // Extraire les données de l'adresse
    final address = json['address'] as Map<String, dynamic>?;
    
    String cityName = address?['city'] ?? 
                      address?['town'] ?? 
                      address?['village'] ?? 
                      address?['municipality'] ??
                      json['name'] ??
                      json['display_name']?.split(',').first ??
                      'Ville inconnue';
    
    return City(
      name: cityName,
      latitude: double.parse(json['lat']),
      longitude: double.parse(json['lon']),
      country: address?['country'],
      isFavorite: false,
    );
  }

  Future<List<Place>> searchPlacesNearby(
    PlaceCategory category,
    double latitude,
    double longitude, {
    double radiusKm = 5,
  }) async {
    try {
      String? overpassTag = _getCategoryTag(category);
      
      if (overpassTag == null) {
        return [];
      }
      
      // Construire la requête Overpass
      final double radiusDeg = radiusKm / 111; // Approximation: 1 degré ≈ 111km
      final double minLat = latitude - radiusDeg;
      final double minLon = longitude - radiusDeg;
      final double maxLat = latitude + radiusDeg;
      final double maxLon = longitude + radiusDeg;
      
      final String query = '[out:json];\n'
          '(\n'
          '  node[$overpassTag]($minLat,$minLon,$maxLat,$maxLon);\n'
          '  way[$overpassTag]($minLat,$minLon,$maxLat,$maxLon);\n'
          ');\n'
          'out center;\n';
      
      // Envoyer la requête à Overpass
      final response = await http.post(
        Uri.parse(_overpassUrl),
        headers: _headers,
        body: query,
      );
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        final List<dynamic> elements = jsonData['elements'] as List<dynamic>? ?? [];
        
        List<Place> places = [];
        for (var element in elements) {
          final place = _placeFromOverpass(element, category);
          if (place != null) {
            places.add(place);
          }
        }
        
        return places;
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }
  
  String? _getCategoryTag(PlaceCategory category) {
    switch (category) {
      case PlaceCategory.restaurant:
        return 'amenity=restaurant';
      case PlaceCategory.museum:
        return 'tourism=museum';
      case PlaceCategory.park:
        return 'leisure=park';
      case PlaceCategory.monument:
        return 'historic=monument';
      case PlaceCategory.cafe:
        return 'amenity=cafe';
      case PlaceCategory.theater:
        return 'amenity=theatre';
      case PlaceCategory.cinema:
        return 'amenity=cinema';
      case PlaceCategory.stadium:
        return 'leisure=stadium';
      case PlaceCategory.concertHall:
        return 'amenity=concert_hall';
      case PlaceCategory.other:
        return null;
    }
  }
  
  Place? _placeFromOverpass(Map<String, dynamic> element, PlaceCategory category) {
    try {
      final tags = element['tags'] as Map<String, dynamic>? ?? {};
      final String? name = tags['name'];
      
      if (name == null) {
        return null;
      }
      
      double? lat;
      double? lon;
      
      // Pour les nodes
      if (element['lat'] != null && element['lon'] != null) {
        lat = (element['lat'] as num).toDouble();
        lon = (element['lon'] as num).toDouble();
      }
      // Pour les ways (on utilise le center)
      else if (element['center'] != null) {
        lat = (element['center']['lat'] as num).toDouble();
        lon = (element['center']['lon'] as num).toDouble();
      }
      
      if (lat == null || lon == null) {
        return null;
      }
      
      return Place(
        cityId: 0,  // Sera défini après
        title: name,
        description: tags['description'],
        category: category,
        latitude: lat,
        longitude: lon,
        address: tags['addr:street'],
        imageUrl: tags['image'],
      );
    } catch (e) {
      return null;
    }
  }
}
