import 'dart:convert';  // Pour json.decode
import 'package:http/http.dart' as http;
import '../models/city.dart';
import '../models/place.dart';
import '../models/comment.dart';
import '../models/weather.dart';

class WeatherApiService {
  // CONFIGURATION DE L'API
  static const String _apiKey = 'b964f690e39e6bc0caf2c143003991ed';
  
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';
  
  static const Map<String, String> _headers = {
    'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
    'Accept': 'application/json',
  };

  // RÉCUPÉRER LA MÉTÉO D'UNE VILLE
  Future<Weather?> getWeatherByCoordinates(double latitude, double longitude) async {
    try {
      // Construire l'URL avec les paramètres
      final String url = '$_baseUrl/weather?lat=$latitude&lon=$longitude&appid=$_apiKey&units=metric&lang=fr';
      
      final response = await http.get(
        Uri.parse(url),
        headers: _headers,
      );
      
      if (response.statusCode == 200) {
        // Décoder le JSON en Map Dart
        final Map<String, dynamic> jsonData = json.decode(response.body);
        
        // Créer et retourner un objet Weather
        return Weather.fromJson(jsonData);
      } else {
        // Erreur HTTP (ex: 404, 500, etc.)
        return null;
      }
    } catch (e) {
      // Erreur de connexion ou de parsing
      return null;
    }
  }
  
  Future<Weather?> getWeatherByCity(String cityName) async {
    try {
      final String url = '$_baseUrl/weather?q=$cityName&appid=$_apiKey&units=metric&lang=fr';
      
      final response = await http.get(
        Uri.parse(url),
        headers: _headers,
      );
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        return Weather.fromJson(jsonData);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }
}
