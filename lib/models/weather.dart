class Weather {
  // PROPRIÉTÉS
  final double temperature;
  
  final double tempMin;
  
  final double tempMax;
  
  final String description;
  
  final String iconCode;
  
  final int humidity;
  
  final double windSpeed;

  // CONSTRUCTEUR
  Weather({
    required this.temperature,
    required this.tempMin,
    required this.tempMax,
    required this.description,
    required this.iconCode,
    required this.humidity,
    required this.windSpeed,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    final main = json['main'] as Map<String, dynamic>;
    
    final weatherList = json['weather'] as List<dynamic>;
    final weather = weatherList.first as Map<String, dynamic>;
    
    final wind = json['wind'] as Map<String, dynamic>;
    
    return Weather(
      temperature: (main['temp'] as num).toDouble(),
      tempMin: (main['temp_min'] as num).toDouble(),
      tempMax: (main['temp_max'] as num).toDouble(),
      description: weather['description'] as String,
      iconCode: weather['icon'] as String,
      humidity: main['humidity'] as int,
      windSpeed: (wind['speed'] as num).toDouble(),
    );
  }

  // MÉTHODES UTILITAIRES
  String get iconUrl => 'https://openweathermap.org/img/wn/$iconCode@2x.png';
  
  String get temperatureDisplay => '${temperature.round()}°C';
  
  String get tempRangeDisplay => '${tempMin.round()}°C - ${tempMax.round()}°C';

  @override
  String toString() {
    return 'Weather(temp: $temperature°C, desc: $description)';
  }
}
