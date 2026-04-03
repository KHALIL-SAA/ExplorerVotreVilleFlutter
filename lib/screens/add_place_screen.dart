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
import '../widgets/custom_text_field.dart';

class AddPlaceScreen extends StatefulWidget {
  const AddPlaceScreen({super.key});

  @override
  State<AddPlaceScreen> createState() => _AddPlaceScreenState();
}

class _AddPlaceScreenState extends State<AddPlaceScreen> {
  // CLÉ DU FORMULAIRE
  final _formKey = GlobalKey<FormState>();

  // CONTRÔLEURS DE CHAMPS
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _imageUrlController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _websiteController = TextEditingController();
  final TextEditingController _openingHoursController = TextEditingController();

  // ÉTAT DU FORMULAIRE
  PlaceCategory _selectedCategory = PlaceCategory.restaurant;
  
  LatLng? _selectedPosition;
  
  final MapController _mapController = MapController();

  // CYCLE DE VIE
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final cityProvider = Provider.of<CityProvider>(context, listen: false);
      
      final args = ModalRoute.of(context)?.settings.arguments as Map?;
      final editPlace = args?['place'] as Place?;
      
      if (editPlace != null) {
        _titleController.text = editPlace.title;
        _descriptionController.text = editPlace.description ?? '';
        _addressController.text = editPlace.address ?? '';
        _imageUrlController.text = editPlace.imageUrl ?? '';
        _phoneController.text = editPlace.phone ?? '';
        _websiteController.text = editPlace.website ?? '';
        _openingHoursController.text = editPlace.openingHours ?? '';
        _selectedCategory = editPlace.category;
        _selectedPosition = LatLng(editPlace.latitude, editPlace.longitude);
      } else if (cityProvider.selectedCity != null) {
        // Mode création : centre sur la ville
        setState(() {
          _selectedPosition = LatLng(
            cityProvider.selectedCity!.latitude,
            cityProvider.selectedCity!.longitude,
          );
        });
      }
      setState(() {});
    });
  }
  
  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _imageUrlController.dispose();
    _phoneController.dispose();
    _websiteController.dispose();
    _openingHoursController.dispose();
    super.dispose();
  }

  // SAUVEGARDE DU LIEU
  void _savePlace() async {
    // Valider le formulaire
    if (!_formKey.currentState!.validate()) {
      return;
    }
    
    if (_selectedPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner une position sur la carte')),
      );
      return;
    }
    
    // Récupérer les providers
    final cityProvider = Provider.of<CityProvider>(context, listen: false);
    final placeProvider = Provider.of<PlaceProvider>(context, listen: false);
    
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    final editPlace = args?['place'] as Place?;
    
    if (editPlace != null) {
      final updatedPlace = editPlace.copyWith(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim().isNotEmpty 
          ? _descriptionController.text.trim() 
          : null,
        category: _selectedCategory,
        latitude: _selectedPosition!.latitude,
        longitude: _selectedPosition!.longitude,
        address: _addressController.text.trim().isNotEmpty 
          ? _addressController.text.trim() 
          : null,
        imageUrl: _imageUrlController.text.trim().isNotEmpty 
          ? _imageUrlController.text.trim() 
          : null,
        phone: _phoneController.text.trim().isNotEmpty 
          ? _phoneController.text.trim() 
          : null,
        website: _websiteController.text.trim().isNotEmpty 
          ? _websiteController.text.trim() 
          : null,
        openingHours: _openingHoursController.text.trim().isNotEmpty 
          ? _openingHoursController.text.trim() 
          : null,
      );
      
      await placeProvider.updatePlace(updatedPlace);
      
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${updatedPlace.title} modifié avec succès !')),
        );
      }
    } else {
      final place = Place(
        cityId: cityProvider.selectedCity!.id!,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim().isNotEmpty 
          ? _descriptionController.text.trim() 
          : null,
        category: _selectedCategory,
        latitude: _selectedPosition!.latitude,
        longitude: _selectedPosition!.longitude,
        address: _addressController.text.trim().isNotEmpty 
          ? _addressController.text.trim() 
          : null,
        imageUrl: _imageUrlController.text.trim().isNotEmpty 
          ? _imageUrlController.text.trim() 
          : null,
        phone: _phoneController.text.trim().isNotEmpty 
          ? _phoneController.text.trim() 
          : null,
        website: _websiteController.text.trim().isNotEmpty 
          ? _websiteController.text.trim() 
          : null,
        openingHours: _openingHoursController.text.trim().isNotEmpty 
          ? _openingHoursController.text.trim() 
          : null,
      );
      
      await placeProvider.addPlace(place);
      
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${place.title} ajouté avec succès !')),
        );
      }
    }
  }

  // CONSTRUCTION DE L'INTERFACE
  @override
  Widget build(BuildContext context) {
    final cityProvider = Provider.of<CityProvider>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Builder(
          builder: (context) {
            final args = ModalRoute.of(context)?.settings.arguments as Map?;
            final isEdit = args?['place'] != null;
            return Text(isEdit ? 'Modifier le lieu' : 'Ajouter un lieu');
          },
        ),
        actions: [
          TextButton.icon(
            onPressed: _savePlace,
            icon: const Icon(Icons.check, color: Colors.white),
            label: const Text('Sauvegarder', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Ville sélectionnée
              if (cityProvider.selectedCity != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.location_city),
                      const SizedBox(width: 8),
                      Text(
                        'Ville : ${cityProvider.selectedCity!.name}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              
              const SizedBox(height: 20),
              
              // CHAMP : Titre (obligatoire)
              CustomTextField(
                controller: _titleController,
                labelText: 'Nom du lieu',
                hintText: 'Ex: Tour Eiffel, Le Louvre...',
                prefixIcon: Icons.title,
                isRequired: true,
              ),
              
              const SizedBox(height: 16),
              
              // CHAMP : Catégorie
              DropdownButtonFormField<PlaceCategory>(
                initialValue: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Catégorie',
                  prefixIcon: Icon(Icons.category),
                  border: OutlineInputBorder(),
                ),
                items: PlaceCategory.values.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Row(
                      children: [
                        Icon(_getCategoryIcon(category), size: 20),
                        const SizedBox(width: 8),
                        Text(PlaceCategoryHelper.getDisplayName(category)),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedCategory = value;
                    });
                  }
                },
              ),
              
              const SizedBox(height: 16),
              
              // CHAMP : Description
              CustomTextField(
                controller: _descriptionController,
                labelText: 'Description',
                hintText: 'Décrivez ce lieu...',
                prefixIcon: Icons.description,
                maxLines: 3,
              ),
              
              const SizedBox(height: 16),
              
              // CHAMP : Adresse
              CustomTextField(
                controller: _addressController,
                labelText: 'Adresse',
                hintText: 'Ex: 5 Avenue Anatole France',
                prefixIcon: Icons.location_on,
              ),
              
              const SizedBox(height: 16),
              
              // CHAMP : URL de l'image
              CustomTextField(
                controller: _imageUrlController,
                labelText: 'URL de l\'image',
                hintText: 'https://...',
                prefixIcon: Icons.image,
                keyboardType: TextInputType.url,
              ),
              
              const SizedBox(height: 16),
              
              // CHAMP : Téléphone
              CustomTextField(
                controller: _phoneController,
                labelText: 'Téléphone (optionnel)',
                hintText: '01 23 45 67 89',
                prefixIcon: Icons.phone,
                keyboardType: TextInputType.phone,
              ),
              
              const SizedBox(height: 16),
              
              // CHAMP : Site web
              CustomTextField(
                controller: _websiteController,
                labelText: 'Site web (optionnel)',
                hintText: 'https://...',
                prefixIcon: Icons.language,
                keyboardType: TextInputType.url,
              ),
              
              const SizedBox(height: 16),
              
              // CHAMP : Horaires
              CustomTextField(
                controller: _openingHoursController,
                labelText: 'Horaires d\'ouverture (optionnel)',
                hintText: 'Lun-Ven: 9h-18h',
                prefixIcon: Icons.access_time,
                maxLines: 2,
              ),
              
              const SizedBox(height: 24),
              
              // CARTE : Sélection de position
              const Text(
                'Position sur la carte *',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Appuyez sur la carte pour placer le marqueur',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
              const SizedBox(height: 8),
              
              Container(
                height: 250,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                clipBehavior: Clip.antiAlias,
                child: FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _selectedPosition ?? 
                      LatLng(
                        cityProvider.selectedCity?.latitude ?? 48.8566,
                        cityProvider.selectedCity?.longitude ?? 2.3522,
                      ),
                    initialZoom: 13,
                    onTap: (tapPosition, latLng) {
                      setState(() {
                        _selectedPosition = latLng;
                      });
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.explorez_votre_ville',
                    ),
                    if (_selectedPosition != null)
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: _selectedPosition!,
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
              
              if (_selectedPosition != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Position : ${_selectedPosition!.latitude.toStringAsFixed(4)}, ${_selectedPosition!.longitude.toStringAsFixed(4)}',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ),
              
              const SizedBox(height: 32),
              
              // BOUTON SAUVEGARDER
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _savePlace,
                  icon: const Icon(Icons.save),
                  label: const Text('Sauvegarder le lieu'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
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
