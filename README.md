# Explorez Votre Ville

Application Flutter de découverte urbaine: recherche de villes, consultation de la meteo, affichage de points d'interet, favoris, commentaires et carte interactive.

## Auteurs

- SEDKAOUI Ilyes
- SAADATE Khalil

## Objectifs du projet

- Rechercher rapidement une ville.
- Recuperer sa meteo en temps reel.
- Explorer des lieux par categories.
- Ajouter des lieux personnalises localement.
- Noter/commenter les lieux.
- Visualiser les lieux sur une carte.

## Fonctionnalites principales

- Recherche de villes via Nominatim (OpenStreetMap).
- Meteo via OpenWeatherMap (temperature, description, icone).
- Recuperation de lieux publics via Overpass API.
- Gestion locale SQLite: villes, lieux, commentaires.
- Gestion de preferences: theme clair/sombre, ville epinglee.
- Architecture Provider pour la gestion d'etat.

## Stack technique

- Flutter / Dart
- Provider
- SQFlite + SQFlite FFI
- Shared Preferences
- HTTP
- Flutter Map + latlong2
- Geolocator

## Structure du projet

```text
lib/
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
  main.dart
```

## Prerequis

- Flutter SDK installe (version compatible Dart 3.9.x)
- Android Studio / VS Code + extension Flutter
- Un emulateur Android ou un appareil physique
- Optionnel desktop: support Windows/Linux/macOS active

## Installation

Depuis le dossier de l'application:

```bash
flutter pub get
```

Lancer en mode debug:

```bash
flutter run
```

Exemples de cibles:

```bash
flutter run -d windows
flutter run -d linux
flutter run -d chrome
```

## Configuration API

Le service meteo utilise actuellement une cle OpenWeatherMap hardcodee dans `lib/api/weather_api_service.dart`.

Pour une publication GitHub propre, recommande:

- Remplacer la cle par une variable d'environnement ou un fichier non versionne.
- Regenerer une cle avant la mise en production si la cle a deja ete exposee.

## Base de donnees locale

Tables principales:

- `cities`
- `places`
- `comments`

Relations:

- 1 ville -> N lieux
- 1 lieu -> N commentaires

## Flux d'utilisation

1. Rechercher une ville depuis l'ecran principal.
2. Consulter la meteo courante.
3. Explorer les lieux proposes par categorie.
4. Ajouter ou modifier un lieu personnel.
5. Ouvrir la fiche d'un lieu pour noter et commenter.
6. Visualiser le lieu sur la carte.

## Captures d'ecran

Les captures sont disponibles dans:

- `assets/captures_ecrans/Home_screen.png`
- `assets/captures_ecrans/Darkmode.png`
- `assets/captures_ecrans/Add_place.png`
- `assets/captures_ecrans/editer_place.png`
- `assets/captures_ecrans/Menu.png`

## Limites connues

- Certaines API publiques peuvent limiter le nombre de requetes.
- La qualite des POI depend des donnees OpenStreetMap.
- La cle meteo doit etre securisee avant diffusion large.

## Pistes d'amelioration

- Authentification utilisateur.
- Synchronisation cloud.
- Cache offline avance.
- Filtres de recherche plus riches.

