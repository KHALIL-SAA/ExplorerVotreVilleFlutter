import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../providers/city_provider.dart';
import '../providers/place_provider.dart';
import '../providers/theme_provider.dart';
import '../models/city.dart';
import '../models/place.dart';
import '../models/comment.dart';
import '../models/weather.dart';
import '../widgets/empty_state.dart';
import '../widgets/custom_text_field.dart';

class PlaceDetailScreen extends StatefulWidget {
  final Place? place;
  
  const PlaceDetailScreen({super.key, this.place});

  @override
  State<PlaceDetailScreen> createState() => _PlaceDetailScreenState();
}

class _PlaceDetailScreenState extends State<PlaceDetailScreen> {
  final TextEditingController _commentController = TextEditingController();
  double _rating = 3.0;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final placeProvider = Provider.of<PlaceProvider>(context);
    
    // Récupérer le lieu depuis le provider pour avoir l'état à jour (favoris, etc.)
    Place? placeNullable;
    if (widget.place != null) {
      // Si le lieu a un ID, chercher la version à jour dans la liste du provider
      if (widget.place!.id != null) {
        placeNullable = placeProvider.places.firstWhere(
          (p) => p.id == widget.place!.id,
          orElse: () => widget.place!,
        );
      } else {
        placeNullable = widget.place;
      }
    } else {
      placeNullable = placeProvider.selectedPlace;
    }
    
    if (placeNullable == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Erreur')),
        body: const Center(child: Text('Aucun lieu sélectionné')),
      );
    }
    
    final place = placeNullable;
    
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // APP BAR AVEC IMAGE (SliverAppBar)
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                place.title,
                style: const TextStyle(
                  shadows: [Shadow(blurRadius: 10, color: Colors.black)],
                ),
              ),
              background: Hero(
                tag: 'place-${place.id}',
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Theme.of(context).primaryColor,
                        Theme.of(context).primaryColor.withOpacity(0.7),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  child: place.imageUrl != null
                    ? Image.network(
                        place.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _buildPlaceholderIcon(place),
                      )
                    : _buildPlaceholderIcon(place),
                ),
              ),
            ),
            actions: [
              // Bouton favori
              IconButton(
                icon: Icon(
                  place.isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: place.isFavorite ? Colors.red : Colors.white,
                ),
                onPressed: () async {
                  await placeProvider.toggleFavorite(place);
                },
              ),
              if (place.id != null)
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      '/add-place',
                      arguments: {'place': place},
                    );
                  },
                  tooltip: 'Modifier',
                ),
              if (place.id != null)
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => _confirmDelete(context, placeProvider, place),
                  tooltip: 'Supprimer',
                ),
            ],
          ),
          
          // CONTENU
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Catégorie et note
                  _buildInfoRow(place),
                  
                  const SizedBox(height: 16),
                  
                  // Message info pour lieux non enregistrés
                  if (place.id == null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.blue.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline, color: Colors.blue, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Pour modifier ou supprimer ce lieu, enregistrez-le d\'abord en l\'ajoutant aux favoris.',
                              style: TextStyle(
                                color: Colors.blue.shade700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  
                  if (place.id == null) const SizedBox(height: 16),
                  
                  // Description
                  if (place.description != null) ...[
                    const Text(
                      'Description',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      place.description!,
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                  ],
                  
                  // Adresse
                  if (place.address != null) ...[
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: Colors.grey),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            place.address!,
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                  
                  // Téléphone
                  if (place.phone != null && place.phone!.isNotEmpty) ...[
                    Row(
                      children: [
                        const Icon(Icons.phone, color: Colors.blue),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            place.phone!,
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                  
                  // Site web
                  if (place.website != null && place.website!.isNotEmpty) ...[
                    Row(
                      children: [
                        const Icon(Icons.language, color: Colors.blue),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            place.website!,
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.blue,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                  
                  // Horaires
                  if (place.openingHours != null && place.openingHours!.isNotEmpty) ...[
                    Row(
                      children: [
                        const Icon(Icons.access_time, color: Colors.blue),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            place.openingHours!,
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                  
                  // Carte
                  _buildMap(place),
                  
                  const SizedBox(height: 24),
                  
                  // Commentaires
                  _buildCommentsSection(placeProvider, place),
                ],
              ),
            ),
          ),
        ],
      ),
      
      // Bouton pour ajouter un commentaire
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddCommentDialog(context, placeProvider, place),
        child: const Icon(Icons.add_comment),
      ),
    );
  }

  // WIDGET : Icône placeholder
  Widget _buildPlaceholderIcon(Place place) {
    return Center(
      child: Icon(
        _getCategoryIcon(place.category),
        size: 100,
        color: Colors.white.withOpacity(0.5),
      ),
    );
  }

  Widget _buildInfoRow(Place place) {
    return Row(
      children: [
        // Catégorie
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _getCategoryIcon(place.category),
                size: 18,
                color: Theme.of(context).primaryColor,
              ),
              const SizedBox(width: 6),
              Text(
                PlaceCategoryHelper.getDisplayName(place.category),
                style: TextStyle(
                  color: Theme.of(context).primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(width: 8),
        
        // Badge non enregistré
        if (place.id == null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue, width: 1),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.cloud, size: 14, color: Colors.blue),
                SizedBox(width: 4),
                Text(
                  'Non enregistré',
                  style: TextStyle(
                    color: Colors.blue,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        
        const Spacer(),
        
        // Note
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.amber.withOpacity(0.2),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.star, size: 18, color: Colors.amber),
              const SizedBox(width: 4),
              Text(
                place.rating.toStringAsFixed(1),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.amber,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMap(Place place) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Localisation',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 200,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: FlutterMap(
            options: MapOptions(
              initialCenter: LatLng(place.latitude, place.longitude),
              initialZoom: 15,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.explorez_votre_ville',
              ),
              // Marqueur du lieu
              MarkerLayer(
                markers: [
                  Marker(
                    point: LatLng(place.latitude, place.longitude),
                    width: 50,
                    height: 50,
                    child: Icon(
                      Icons.location_on,
                      color: Theme.of(context).primaryColor,
                      size: 50,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // WIDGET : Section commentaires
  Widget _buildCommentsSection(PlaceProvider placeProvider, Place place) {
    final comments = placeProvider.comments;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Commentaires',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${comments.length}',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        
        if (comments.isEmpty)
          SizedBox(
            height: 150,
            child: EmptyState(
              icon: Icons.comment_outlined,
              title: 'Aucun commentaire',
              message: 'Soyez le premier à donner votre avis !',
            ),
          )
        else
          ...comments.map((comment) => _buildCommentCard(comment, placeProvider)),
      ],
    );
  }

  // WIDGET : Carte de commentaire
  Widget _buildCommentCard(Comment comment, PlaceProvider placeProvider) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Note du commentaire
                if (comment.rating != null)
                  Row(
                    children: List.generate(5, (index) {
                      return Icon(
                        index < comment.rating! ? Icons.star : Icons.star_border,
                        size: 16,
                        color: Colors.amber,
                      );
                    }),
                  ),
                const Spacer(),
                // Date
                Text(
                  _formatDate(comment.createdAt),
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                // Bouton supprimer
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 18),
                  onPressed: () => placeProvider.deleteComment(
                    comment.id!,
                    comment.placeId,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(comment.content),
          ],
        ),
      ),
    );
  }

  void _showAddCommentDialog(BuildContext context, PlaceProvider provider, Place place) {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Ajouter un commentaire'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Champ de texte
              CustomTextField(
                controller: _commentController,
                labelText: 'Votre commentaire',
                hintText: 'Partagez votre avis...',
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              // Note avec étoiles
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Note : '),
                  ...List.generate(5, (index) {
                    return IconButton(
                      icon: Icon(
                        index < _rating ? Icons.star : Icons.star_border,
                        color: Colors.amber,
                      ),
                      onPressed: () {
                        setDialogState(() {
                          _rating = index + 1.0;
                        });
                      },
                    );
                  }),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () {
                if (_commentController.text.isNotEmpty) {
                  final comment = Comment(
                    placeId: place.id!,
                    content: _commentController.text,
                    rating: _rating,
                  );
                  provider.addComment(comment);
                  _commentController.clear();
                  _rating = 3.0;
                  Navigator.pop(context);
                }
              },
              child: const Text('Ajouter'),
            ),
          ],
        ),
      ),
    );
  }

  // DIALOG : Confirmer suppression
  void _confirmDelete(BuildContext context, PlaceProvider provider, Place place) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer ce lieu ?'),
        content: Text('Voulez-vous vraiment supprimer "${place.title}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              provider.deletePlace(place.id!);
              Navigator.pop(context);  // Fermer le dialog
              Navigator.pop(context);  // Retourner à la liste
            },
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  // MÉTHODES UTILITAIRES
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
  
  IconData _getCategoryIcon(PlaceCategory category) {
    switch (category) {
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
