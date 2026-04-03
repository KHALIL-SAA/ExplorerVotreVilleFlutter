enum PlaceCategory {
  restaurant,    // Restaurant
  museum,        // Musée
  park,          // Parc
  monument,      // Monument
  cafe,          // Café
  theater,       // Théâtre
  cinema,        // Cinéma
  stadium,       // Stade
  concertHall,   // Salle de concert
  other,         // Autre
}

class PlaceCategoryHelper {
  static String getDisplayName(PlaceCategory category) {
    switch (category) {
      case PlaceCategory.restaurant:
        return 'Restaurant';
      case PlaceCategory.museum:
        return 'Musée';
      case PlaceCategory.park:
        return 'Parc';
      case PlaceCategory.monument:
        return 'Monument';
      case PlaceCategory.cafe:
        return 'Café';
      case PlaceCategory.theater:
        return 'Théâtre';
      case PlaceCategory.cinema:
        return 'Cinéma';
      case PlaceCategory.stadium:
        return 'Stade';
      case PlaceCategory.concertHall:
        return 'Salle de concert';
      case PlaceCategory.other:
        return 'Autre';
    }
  }
  
  static String getIconName(PlaceCategory category) {
    switch (category) {
      case PlaceCategory.restaurant:
        return 'restaurant';
      case PlaceCategory.museum:
        return 'museum';
      case PlaceCategory.park:
        return 'park';
      case PlaceCategory.monument:
        return 'account_balance';
      case PlaceCategory.cafe:
        return 'local_cafe';
      case PlaceCategory.theater:
        return 'theater_comedy';
      case PlaceCategory.cinema:
        return 'movie';
      case PlaceCategory.stadium:
        return 'stadium';
      case PlaceCategory.concertHall:
        return 'music_note';
      case PlaceCategory.other:
        return 'place';
    }
  }
}

class Place {
  // PROPRIÉTÉS
  final int? id;
  
  final int cityId;
  
  final String title;
  
  final String? description;
  
  final PlaceCategory category;
  
  final String? imageUrl;
  
  final double latitude;
  
  final double longitude;
  
  final String? address;
  
  final double rating;
  
  final bool isFavorite;
  
  final DateTime createdAt;
  
  final String? phone;
  
  final String? website;
  
  final String? openingHours;

  // CONSTRUCTEUR
  Place({
    this.id,
    required this.cityId,
    required this.title,
    this.description,
    required this.category,
    this.imageUrl,
    required this.latitude,
    required this.longitude,
    this.address,
    this.rating = 0.0,              // Note par défaut: 0
    this.isFavorite = false,
    DateTime? createdAt,             // Paramètre optionnel
    this.phone,
    this.website,
    this.openingHours,
  }) : createdAt = createdAt ?? DateTime.now();  // Si non fourni, utilise la date actuelle

  // MÉTHODES DE CONVERSION
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'cityId': cityId,
      'title': title,
      'description': description,
      'category': category.name,
      'imageUrl': imageUrl,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'rating': rating,
      'isFavorite': isFavorite ? 1 : 0,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'phone': phone,
      'website': website,
      'openingHours': openingHours,
    };
  }
  
  factory Place.fromMap(Map<String, dynamic> map) {
    return Place(
      id: map['id'] as int?,
      cityId: map['cityId'] as int,
      title: map['title'] as String,
      description: map['description'] as String?,
      // Conversion String -> enum
      category: PlaceCategory.values.firstWhere(
        (e) => e.name == map['category'],
        orElse: () => PlaceCategory.other,  // Valeur par défaut si non trouvé
      ),
      imageUrl: map['imageUrl'] as String?,
      latitude: map['latitude'] as double,
      longitude: map['longitude'] as double,
      address: map['address'] as String?,
      rating: (map['rating'] as num).toDouble(),  // num peut être int ou double
      isFavorite: map['isFavorite'] == 1,
      // Conversion millisecondes -> DateTime
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
    );
  }
  
  Place copyWith({
    int? id,
    int? cityId,
    String? title,
    String? description,
    PlaceCategory? category,
    String? imageUrl,
    double? latitude,
    double? longitude,
    String? address,
    double? rating,
    bool? isFavorite,
    DateTime? createdAt,
    String? phone,
    String? website,
    String? openingHours,
  }) {
    return Place(
      id: id ?? this.id,
      cityId: cityId ?? this.cityId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
      rating: rating ?? this.rating,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      phone: phone ?? this.phone,
      website: website ?? this.website,
      openingHours: openingHours ?? this.openingHours,
    );
  }

  @override
  String toString() {
    return 'Place(id: $id, title: $title, category: ${PlaceCategoryHelper.getDisplayName(category)}, cityId: $cityId)';
  }
}
