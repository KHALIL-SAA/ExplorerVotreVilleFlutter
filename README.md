# Explorez Votre Ville (Flutter)

Application Flutter de decouverte urbaine: recherche de villes, meteo, lieux d'interet, favoris, commentaires et carte interactive.

## Auteurs

- SEDKAOUI Ilyes
- SAADATE Khalil

## Objectif

Permettre a un utilisateur de choisir une ville et d'explorer les lieux autour de lui avec une experience mobile moderne, tout en conservant ses donnees localement.

## Fonctionnalites

- Recherche de villes avec Nominatim.
- Recuperation meteo en temps reel avec OpenWeatherMap.
- Recherche de POI via Overpass API.
- Ajout/modification/suppression de lieux locaux.
- Notes et commentaires.
- Gestion des favoris.
- Carte interactive (Flutter Map).
- Theme clair/sombre persistant.

## Architecture technique

```text
lib/
  main.dart
  api/
    place_api_service.dart
    weather_api_service.dart
  db/
    database_helper.dart
    preferences_service.dart
  models/
    city.dart
    place.dart
    comment.dart
    weather.dart
  providers/
    city_provider.dart
    place_provider.dart
    theme_provider.dart
  screens/
    splash_screen.dart
    home_screen.dart
    place_detail_screen.dart
    add_place_screen.dart
  widgets/
    place_card.dart
    custom_text_field.dart
    empty_state.dart
    loading_indicator.dart

assets/
  captures_ecrans/
```

## Technologies et dependances

- Flutter / Dart
- provider
- sqflite + sqflite_common_ffi
- shared_preferences
- http
- flutter_map + latlong2
- geolocator

## Prerequis

- Flutter SDK (Dart 3.9.x compatible)
- Emulateur Android/iOS, navigateur web ou desktop target
- Connexion internet pour les API externes

## Installation

```bash
flutter pub get
```

## Execution

Run standard:

```bash
flutter run
```

Cibles possibles:

```bash
flutter run -d windows
flutter run -d linux
flutter run -d chrome
```

## Configuration API

Le service meteo utilise une cle OpenWeatherMap dans `lib/api/weather_api_service.dart`.

Recommandation forte avant publication publique:

1. Remplacer la cle hardcodee par une variable d'environnement.
2. Regenerer la cle si elle a deja ete exposee.

## Donnees locales

Base SQLite avec tables:

- `cities`
- `places`
- `comments`

Relations:

- 1 ville -> N lieux
- 1 lieu -> N commentaires

## Workflow utilisateur

1. Rechercher une ville.
2. Afficher meteo et lieux proposes.
3. Filtrer par categorie.
4. Ajouter ou editer un lieu personnel.
5. Consulter details, ajouter une note et un commentaire.
6. Ouvrir la carte.

## Captures d'ecran (dans assets)

Les images sont stockees dans `assets/captures_ecrans/` et affichees ci-dessous.

### Ecran principal

![Home](assets/captures_ecrans/Home_screen.png)

### Mode sombre

![Dark mode](assets/captures_ecrans/Darkmode.png)

### Ajout d'un lieu

![Add place](assets/captures_ecrans/Add_place.png)

### Edition d'un lieu

![Edit place](assets/captures_ecrans/editer_place.png)

### Menu

![Menu](assets/captures_ecrans/Menu.png)

## Limitations

- Dependance a des API publiques (quota/latence).
- Qualite POI dependante des donnees OSM.
- Pas de synchronisation cloud native.

## Roadmap

- Authentification utilisateur.
- Historique et recommandations de lieux.
- Mode hors-ligne avance.
- Synchronisation multi-appareils.

