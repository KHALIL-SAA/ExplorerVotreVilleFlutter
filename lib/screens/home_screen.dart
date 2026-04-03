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
import '../widgets/loading_indicator.dart';
import '../widgets/place_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _placeSearchController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  PlaceCategory? _activeCategory;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      final cityProvider = Provider.of<CityProvider>(context, listen: false);
      final placeProvider = Provider.of<PlaceProvider>(context, listen: false);

      // Charger d'abord la ville épinglée
      final pinnedCity = await cityProvider.getPinnedCity();
      
      if (pinnedCity != null) {
        await cityProvider.selectCity(pinnedCity);
        await placeProvider.loadPlaces(pinnedCity.id!);
      } else {
        // Sinon charger les villes normalement
        await cityProvider.loadCities();
        
        final existingCity = cityProvider.selectedCity;
        if (existingCity != null) {
          await placeProvider.loadPlaces(existingCity.id!);
        }
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _placeSearchController.dispose();
    super.dispose();
  }

  Future<void> _searchCity() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    setState(() {}); // Refresh pour montrer le loading
    
    await Provider.of<CityProvider>(context, listen: false).searchCities(query);
    
    setState(() {}); // Refresh après chargement
  }

  @override
  Widget build(BuildContext context) {
    final cityProvider = Provider.of<CityProvider>(context);
    final placeProvider = Provider.of<PlaceProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);

    final places = _filteredPlaces(placeProvider);

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: const Text('Explorez Votre Ville'),
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        actions: [
          IconButton(
            icon: Icon(
              themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode,
            ),
            onPressed: () {
              Provider.of<ThemeProvider>(context, listen: false).toggleTheme();
            },
          ),
          if (cityProvider.selectedCity != null)
            IconButton(
              icon: const Icon(Icons.map),
              onPressed: () {
                // TODO: Carte intégrée dans home_screen;
              },
            ),
        ],
      ),
      drawer: _buildDrawer(cityProvider, placeProvider),
      body: Column(
        children: [
          _buildSearchBar(cityProvider),
          if (cityProvider.selectedCity != null)
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _buildWeatherCard(cityProvider),
                  _buildCategoryButtons(placeProvider),
                  _buildLoadApiButton(placeProvider, cityProvider),
                  _buildMapPreview(cityProvider, places),
                  _buildPlaceSearchBar(), // NOUVEAU
                  _buildFavoritesSection(placeProvider),
                  _buildPlacesList(placeProvider, places),
                ],
              ),
            )
          else
            Expanded(
              child: EmptyState(
                icon: Icons.search,
                title: 'Recherchez une ville',
                message: 'pour commencer votre exploration',
              ),
            ),
        ],
      ),
      floatingActionButton: cityProvider.selectedCity != null
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.pushNamed(context, '/add-place');
              },
              icon: const Icon(Icons.add),
              label: const Text('Ajouter'),
            )
          : null,
    );
  }

  // DRAWER : Menu latéral "Mes Villes"
  Widget _buildDrawer(CityProvider cityProvider, PlaceProvider placeProvider) {
    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
            ),
            child: const Text(
              'Mes Villes',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                // Dernières recherches (top 3)
                if (cityProvider.recentSearches.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: Row(
                      children: const [
                        Icon(Icons.history, size: 18),
                        SizedBox(width: 8),
                        Text('Dernières recherches'),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: cityProvider.recentSearches.map((query) {
                        return ActionChip(
                          label: Text(query),
                          onPressed: () async {
                            _searchController.text = query;
                            await _searchCity();
                            Navigator.pop(context);
                          },
                        );
                      }).toList(),
                    ),
                  ),
                  const Divider(),
                ],

                // Villes favorites uniquement
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: const [
                      Icon(Icons.star, color: Colors.amber),
                      SizedBox(width: 8),
                      Text(
                        'Villes favorites',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                if (cityProvider.favoriteCities.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text('Aucune ville en favori pour le moment.'),
                  )
                else
                  ...cityProvider.favoriteCities.map((city) {
                    return ListTile(
                      leading: const Icon(Icons.location_city),
                      title: Text(city.name),
                      subtitle: Text(city.country ?? ''),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Bouton épingler
                          IconButton(
                            icon: Icon(
                              city.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                              color: city.isPinned ? Colors.orange : Colors.grey,
                            ),
                            onPressed: () {
                              Provider.of<CityProvider>(context, listen: false)
                                  .togglePinned(city);
                            },
                            tooltip: city.isPinned 
                                ? 'Retirer l\'épingle' 
                                : 'Épingler (ville au démarrage)',
                          ),
                          // Bouton favori
                          IconButton(
                            icon: const Icon(Icons.favorite, color: Colors.red),
                            onPressed: () {
                              Provider.of<CityProvider>(context, listen: false)
                                  .toggleFavorite(city);
                            },
                          ),
                        ],
                      ),
                      onTap: () async {
                        await _onCitySelected(cityProvider, city);
                        if (mounted) Navigator.pop(context);
                      },
                    );
                  }),
                
                const Divider(),
                
                // Boutons d'administration
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Gestion des données',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 12),
                      
                      // Bouton vider historique
                      ListTile(
                        leading: const Icon(Icons.history, color: Colors.orange),
                        title: const Text('Vider l\'historique'),
                        subtitle: const Text('Supprimer les dernières recherches'),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          _showClearHistoryDialog(context, cityProvider);
                        },
                      ),
                      
                      const SizedBox(height: 8),
                      
                      // Bouton vider la DB
                      ListTile(
                        leading: const Icon(Icons.delete_sweep, color: Colors.red),
                        title: const Text('Vider la base de données'),
                        subtitle: const Text('Supprimer toutes les données'),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          _showClearDatabaseDialog(context, cityProvider);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // DIALOG : Vider l'historique
  void _showClearHistoryDialog(BuildContext context, CityProvider cityProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Vider l\'historique ?'),
        content: const Text('Cela supprimera toutes vos recherches récentes.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            onPressed: () async {
              await cityProvider.clearSearchHistory();
              if (mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Historique vidé avec succès'),
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            },
            child: const Text('Vider', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // DIALOG : Vider la base de données
  void _showClearDatabaseDialog(BuildContext context, CityProvider cityProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('⚠️ Vider la base de données ?'),
        content: const Text(
          'Attention ! Cela supprimera définitivement toutes vos villes, lieux et commentaires.\n\nCette action ne peut pas être annulée.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await cityProvider.clearDatabase();
              if (mounted) {
                Navigator.pop(context);
                // Fermer le drawer
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Base de données vidée avec succès'),
                    duration: Duration(seconds: 2),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Vider', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // Barre de recherche
  Widget _buildSearchBar(CityProvider cityProvider) {
    final isSearching = cityProvider.isLoading && _searchController.text.isNotEmpty;
    
    return Container(
      padding: const EdgeInsets.all(16),
      color: Theme.of(context).primaryColor.withOpacity(0.1),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Rechercher une ville...',
              prefixIcon: isSearching
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        cityProvider.clearSearchResults();
                        setState(() {});
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              filled: true,
              fillColor: Theme.of(context).cardColor,
            ),
            onChanged: (value) {
              setState(() {});
              if (value.length >= 2) {
                _searchCity();
              } else if (value.isEmpty) {
                cityProvider.clearSearchResults();
              }
            },
            onSubmitted: (_) => _searchCity(),
          ),
          if (cityProvider.searchResults.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 8),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: cityProvider.searchResults.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final city = cityProvider.searchResults[index];
                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () async {
                        await _onCitySelected(cityProvider, city);
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.location_city),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    city.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (city.country != null)
                                    Text(
                                      city.country!,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(
                                city.isFavorite ? Icons.favorite : Icons.favorite_border,
                                color: city.isFavorite ? Colors.red : Colors.grey,
                              ),
                              onPressed: () {
                                Provider.of<CityProvider>(context, listen: false).toggleFavorite(city);
                              },
                              tooltip: city.isFavorite ? 'Retirer des favoris' : 'Ajouter aux favoris',
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          if (cityProvider.isLoading)
            LoadingIndicator(
              message: 'Chargement des résultats...',
            ),
        ],
      ),
    );
  }

  Future<void> _onCitySelected(CityProvider cityProvider, City city) async {
    await cityProvider.selectCity(city);

    _searchController.clear();
    cityProvider.clearSearchResults();

    if (mounted && cityProvider.selectedCity != null) {
      await Provider.of<PlaceProvider>(context, listen: false).loadPlaces(
        cityProvider.selectedCity!.id!,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${city.name} sélectionnée!'),
            duration: const Duration(seconds: 2),
            backgroundColor: Colors.green,
          ),
        );
      }
    }

    if (mounted) setState(() {});
  }

  // Carte météo
  Widget _buildWeatherCard(CityProvider cityProvider) {
    final city = cityProvider.selectedCity!;
    final weather = cityProvider.currentWeather;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).primaryColor,
            Theme.of(context).primaryColor.withOpacity(0.6),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).primaryColor.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            city.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            city.isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: Colors.red,
                            size: 28,
                          ),
                          onPressed: () {
                            Provider.of<CityProvider>(context, listen: false).toggleFavorite(city);
                          },
                          tooltip: city.isFavorite ? 'Retirer des favoris' : 'Ajouter aux favoris',
                        ),
                      ],
                    ),
                    if (weather != null)
                      Text(
                        weather.description,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                  ],
                ),
              ),
              if (weather != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${weather.temperature.round()}°C',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Min ${weather.tempMin.round()}°  Max ${weather.tempMax.round()}°',
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildWeatherInfo(
                icon: Icons.water_drop,
                label: 'Humidité',
                value: weather != null ? '${weather.humidity}%' : 'N/A',
              ),
              _buildWeatherInfo(
                icon: Icons.air,
                label: 'Vent',
                value: weather != null ? '${weather.windSpeed.toStringAsFixed(1)} m/s' : 'N/A',
              ),
              _buildWeatherInfo(
                icon: Icons.thermostat,
                label: 'Temp plage',
                value: weather != null ? '${weather.tempMin.round()}° / ${weather.tempMax.round()}°' : 'N/A',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherInfo({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 20),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  // Boutons des catégories
  Widget _buildCategoryButtons(PlaceProvider placeProvider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            ChoiceChip(
              label: const Text('Toutes'),
              selected: _activeCategory == null,
              onSelected: (_) {
                setState(() => _activeCategory = null);
              },
            ),
            const SizedBox(width: 8),
            ...PlaceCategory.values.take(7).map((category) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_getCategoryIcon(category), size: 16),
                      const SizedBox(width: 6),
                      Text(PlaceCategoryHelper.getDisplayName(category)),
                    ],
                  ),
                  selected: _activeCategory == category,
                  selectedColor: _categoryColor(category).withOpacity(0.25),
                  onSelected: (_) {
                    setState(() => _activeCategory = category);
                  },
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadApiButton(PlaceProvider placeProvider, CityProvider cityProvider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ElevatedButton.icon(
        onPressed: cityProvider.selectedCity == null || placeProvider.isLoading
            ? null
            : () async {
                final city = cityProvider.selectedCity;
                if (city != null) {
                  if (placeProvider.apiPlaces.isEmpty && !placeProvider.showApiPlaces) {
                    await placeProvider.loadPlacesFromApiOnly(city);
                    placeProvider.toggleApiPlaces();
                  } else {
                    placeProvider.toggleApiPlaces();
                  }
                }
              },
        icon: placeProvider.isLoading
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Icon(placeProvider.showApiPlaces 
                ? Icons.visibility_off 
                : Icons.cloud_download),
        label: Text(placeProvider.showApiPlaces 
            ? 'Masquer les lieux' 
            : 'Afficher les lieux'),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }

  // Liste des lieux
  Widget _buildPlacesList(PlaceProvider placeProvider, List<Place> places) {
    if (places.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.location_off,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Aucun lieu trouvé',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Explorez la carte ou ajoutez un lieu',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      padding: const EdgeInsets.all(16),
      itemCount: places.length,
      itemBuilder: (context, index) {
        final place = places[index];
        return PlaceCard(
          place: place,
        );
      },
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

  Color _categoryColor(PlaceCategory category) {
    switch (category) {
      case PlaceCategory.park:
        return Colors.green;
      case PlaceCategory.museum:
        return Colors.indigo;
      case PlaceCategory.restaurant:
        return Colors.orange;
      case PlaceCategory.monument:
        return Colors.blueGrey;
      case PlaceCategory.cafe:
        return Colors.brown;
      case PlaceCategory.theater:
        return Colors.purple;
      case PlaceCategory.cinema:
        return Colors.deepPurple;
      case PlaceCategory.stadium:
        return Colors.teal;
      case PlaceCategory.concertHall:
        return Colors.redAccent;
      case PlaceCategory.other:
        return Colors.grey;
    }
  }

  List<Place> _filteredPlaces(PlaceProvider provider) {
    List<Place> base;
    
    if (provider.showApiPlaces) {
      base = [...provider.places, ...provider.apiPlaces];
    } else {
      base = provider.places;
    }
    
    if (_activeCategory != null) {
      base = base.where((p) => p.category == _activeCategory).toList();
    }
    
    // Appliquer le filtre de recherche
    base = _filterPlacesBySearch(base);
    
    return base;
  }

  Widget _buildMapPreview(CityProvider cityProvider, List<Place> places) {
    final center = LatLng(
      cityProvider.selectedCity!.latitude,
      cityProvider.selectedCity!.longitude,
    );
    
    final placeProvider = Provider.of<PlaceProvider>(context, listen: false);

    final markers = places.isNotEmpty
        ? places
            .map(
              (p) => Marker(
                point: LatLng(p.latitude, p.longitude),
                width: 40,
                height: 40,
                child: GestureDetector(
                  onTap: () async {
                    await placeProvider.selectPlace(p);
                    if (context.mounted) {
                      Navigator.pushNamed(context, '/place-detail');
                    }
                  },
                  child: Icon(
                    _getCategoryIcon(p.category),
                    color: _categoryColor(p.category),
                    size: 32,
                  ),
                ),
              ),
            )
            .toList()
        : <Marker>[];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: GestureDetector(
        onTap: () {
          showDialog(
            context: context,
            builder: (context) => Dialog(
              child: Container(
                height: MediaQuery.of(context).size.height * 0.8,
                width: MediaQuery.of(context).size.width * 0.9,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      color: Theme.of(context).primaryColor,
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Carte - ${cityProvider.selectedCity!.name}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.white),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: FlutterMap(
                        options: MapOptions(
                          initialCenter: center,
                          initialZoom: 13.0,
                        ),
                        children: [
                          TileLayer(
                            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.example.explorez_votre_ville',
                          ),
                          MarkerLayer(markers: markers),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              SizedBox(
                height: 220,
                child: FlutterMap(
                  key: ValueKey(cityProvider.selectedCity?.id ?? 'map'),
                  options: MapOptions(
                    initialCenter: center,
                    initialZoom: 12.5,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.explorez_votre_ville',
                    ),
                    MarkerLayer(markers: markers),
                  ],
                ),
              ),
              Positioned(
                right: 12,
                top: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.location_on, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        '${places.length} lieu(x)',
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.open_in_full, size: 14),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFavoritesSection(PlaceProvider placeProvider) {
    final favorites = placeProvider.favoritePlaces;
    if (favorites.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Mes lieux favoris',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 150,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: favorites.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final place = favorites[index];
                return AspectRatio(
                  aspectRatio: 4 / 5,
                  child: InkWell(
                    onTap: () {
                      Provider.of<PlaceProvider>(context, listen: false).selectPlace(place);
                      Navigator.pushNamed(context, '/place-detail');
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: LinearGradient(
                          colors: [
                            _categoryColor(place.category).withOpacity(0.8),
                            _categoryColor(place.category).withOpacity(0.5),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: Colors.white.withOpacity(0.8),
                            child: Icon(
                              _getCategoryIcon(place.category),
                              color: _categoryColor(place.category),
                            ),
                          ),
                          Text(
                            place.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
  
  // Barre de recherche de lieu
  Widget _buildPlaceSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: TextField(
        controller: _placeSearchController,
        decoration: InputDecoration(
          hintText: 'Rechercher un lieu...',
          prefixIcon: const Icon(Icons.place),
          suffixIcon: _placeSearchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _placeSearchController.clear();
                    setState(() {
                      _activeCategory = null; // Réinitialiser le filtre
                    });
                  },
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          filled: true,
          fillColor: Theme.of(context).cardColor,
        ),
        onChanged: (value) {
          setState(() {}); // Rafraîchir pour filtrer
        },
      ),
    );
  }
  
  // Filtrer les lieux par recherche
  List<Place> _filterPlacesBySearch(List<Place> places) {
    final query = _placeSearchController.text.trim().toLowerCase();
    if (query.isEmpty) return places;
    
    return places.where((place) {
      final titleMatch = place.title.toLowerCase().contains(query);
      final addressMatch = place.address?.toLowerCase().contains(query) ?? false;
      final categoryMatch = PlaceCategoryHelper.getDisplayName(place.category)
          .toLowerCase()
          .contains(query);
      
      return titleMatch || addressMatch || categoryMatch;
    }).toList();
  }
}
