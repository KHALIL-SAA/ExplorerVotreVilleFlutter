import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/place.dart';
import '../models/city.dart';
import '../models/comment.dart';
import '../models/weather.dart';
import '../providers/place_provider.dart';

class PlaceCard extends StatelessWidget {
  final Place place;
  
  final bool showFavoriteIcon;

  const PlaceCard({
    super.key,
    required this.place,
    this.showFavoriteIcon = true,
  });

  Color _getCategoryColor() {
    switch (place.category) {
      case PlaceCategory.restaurant:
        return Colors.orange;
      case PlaceCategory.museum:
        return Colors.purple;
      case PlaceCategory.park:
        return Colors.green;
      case PlaceCategory.monument:
        return Colors.blue;
      case PlaceCategory.cafe:
        return Colors.brown;
      case PlaceCategory.theater:
        return Colors.pink;
      case PlaceCategory.cinema:
        return Colors.red;
      case PlaceCategory.stadium:
        return Colors.indigo;
      case PlaceCategory.concertHall:
        return Colors.deepPurple;
      case PlaceCategory.other:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () async {
          final placeProvider = Provider.of<PlaceProvider>(context, listen: false);
          await placeProvider.selectPlace(place);
          if (context.mounted) {
            Navigator.pushNamed(context, '/place-detail');
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Icône de la catégorie
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: _getCategoryColor().withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _getCategoryIcon(),
                  color: _getCategoryColor(),
                  size: 28,
                ),
              ),
              
              const SizedBox(width: 12),
              
              // Informations du lieu
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Titre
                    Text(
                      place.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    
                    const SizedBox(height: 4),
                    
                    // Catégorie
                    Text(
                      PlaceCategoryHelper.getDisplayName(place.category),
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    
                    const SizedBox(height: 4),
                    
                    // Note si disponible
                    if (place.rating != null && place.rating! > 0)
                      Row(
                        children: [
                          const Icon(Icons.star, size: 16, color: Colors.amber),
                          const SizedBox(width: 4),
                          Text(
                            place.rating!.toStringAsFixed(1),
                            style: const TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              
              // Bouton favori
              if (showFavoriteIcon)
                IconButton(
                  icon: Icon(
                    place.isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: place.isFavorite ? Colors.red : null,
                  ),
                  onPressed: () async {
                    final placeProvider = Provider.of<PlaceProvider>(context, listen: false);
                    await placeProvider.toggleFavorite(place);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
  
  IconData _getCategoryIcon() {
    switch (place.category) {
      case PlaceCategory.restaurant:
        return Icons.restaurant;
      case PlaceCategory.museum:
        return Icons.museum;
      case PlaceCategory.park:
        return Icons.park;
      case PlaceCategory.monument:
        return Icons.account_balance;
      case PlaceCategory.cafe:
        return Icons.local_cafe;
      case PlaceCategory.theater:
        return Icons.theater_comedy;
      case PlaceCategory.cinema:
        return Icons.movie;
      case PlaceCategory.stadium:
        return Icons.stadium;
      case PlaceCategory.concertHall:
        return Icons.music_note;
      case PlaceCategory.other:
        return Icons.place;
    }
  }
}
