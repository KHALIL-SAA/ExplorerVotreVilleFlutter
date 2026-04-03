class City {
  // PROPRIÉTÉS
  final int? id;
  
  final String name;
  
  final double latitude;
  
  final double longitude;
  
  final String? country;
  
  final bool isFavorite;
  
  final bool isPinned;

  // CONSTRUCTEUR
  City({
    this.id,                        // Optionnel car généré par SQLite
    required this.name,             // Obligatoire
    required this.latitude,         // Obligatoire
    required this.longitude,        // Obligatoire
    this.country,                   // Optionnel
    this.isFavorite = false,        // Optionnel avec valeur par défaut
    this.isPinned = false,          // Optionnel avec valeur par défaut
  });

  // MÉTHODES DE CONVERSION
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'latitude': latitude,
      'longitude': longitude,
      'country': country,
      // On convertit: true = 1, false = 0
      'isFavorite': isFavorite ? 1 : 0,
      'isPinned': isPinned ? 1 : 0,
    };
  }
  
  factory City.fromMap(Map<String, dynamic> map) {
    return City(
      id: map['id'] as int?,
      name: map['name'] as String,
      latitude: map['latitude'] as double,
      longitude: map['longitude'] as double,
      country: map['country'] as String?,
      isFavorite: map['isFavorite'] == 1,
      isPinned: map['isPinned'] == 1,
    );
  }
  
  City copyWith({
    int? id,
    String? name,
    double? latitude,
    double? longitude,
    String? country,
    bool? isFavorite,
    bool? isPinned,
  }) {
    return City(
      // utilise la valeur à droite
      id: id ?? this.id,
      name: name ?? this.name,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      country: country ?? this.country,
      isFavorite: isFavorite ?? this.isFavorite,
      isPinned: isPinned ?? this.isPinned,
    );
  }

  // MÉTHODES UTILITAIRES
  @override
  String toString() {
    return 'City(id: $id, name: $name, country: $country, lat: $latitude, lng: $longitude, fav: $isFavorite)';
  }
}
