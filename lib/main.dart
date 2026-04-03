import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

import 'providers/city_provider.dart';
import 'providers/place_provider.dart';
import 'providers/theme_provider.dart';

// Import des écrans
import 'screens/home_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/place_detail_screen.dart';
import 'screens/add_place_screen.dart';

import 'package:sqflite_common_ffi/sqflite_ffi.dart' as sqflite_ffi;

// FONCTION MAIN
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  if (!kIsWeb) {
    try {
      if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
        sqflite_ffi.sqfliteFfiInit();
        // ignore: avoid_print
      }
    } catch (e) {
      // ignore: avoid_print
    }
  }
  
  final themeProvider = ThemeProvider();
  await themeProvider.loadTheme();
  
  // Lancer l'application
  runApp(MyApp(themeProvider: themeProvider));
}

// WIDGET PRINCIPAL DE L'APPLICATION
// - Les routes de navigation
class MyApp extends StatelessWidget {
  final ThemeProvider themeProvider;
  
  const MyApp({super.key, required this.themeProvider});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CityProvider(),
      child: ChangeNotifierProvider(
        create: (_) => PlaceProvider(),
        child: ChangeNotifierProvider(
          create: (_) => themeProvider,
          
          child: Builder(
            builder: (context) {
              final themeProvider = Provider.of<ThemeProvider>(context);
              return MaterialApp(
            title: 'Explorez Votre Ville',
            
            debugShowCheckedModeBanner: false,
            
            // THÈME CLAIR
            theme: ThemeData(
              // Couleur principale de l'application
              primarySwatch: Colors.blue,
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.blue,
                brightness: Brightness.light,
              ),
              
              // Thème de l'AppBar
              appBarTheme: const AppBarTheme(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                elevation: 2,
              ),
              
              // Thème des cartes
              cardTheme: CardThemeData(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              
              // Thème des boutons
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              
              // Thème des champs de texte
              inputDecorationTheme: InputDecorationTheme(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
            
            // THÈME SOMBRE
            darkTheme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.blue,
                brightness: Brightness.dark,
              ),
              
              // Thème de l'AppBar en mode sombre
              appBarTheme: AppBarTheme(
                backgroundColor: Colors.grey[900],
                foregroundColor: Colors.white,
                elevation: 2,
              ),
              
              // Thème des cartes en mode sombre
              cardTheme: CardThemeData(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              
              // Thème des boutons en mode sombre
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              
              inputDecorationTheme: InputDecorationTheme(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
            
            // MODE DU THÈME
            themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            
            // ÉCRAN DE DÉMARRAGE
            home: const SplashScreen(),
            
            // ROUTES NOMMÉES
            routes: {
              '/home': (context) => const HomeScreen(),
              '/place-detail': (context) => const PlaceDetailScreen(),
              '/add-place': (context) => const AddPlaceScreen(),
            },
          );
        },
      ),
        ),
      ),
    );
  }
}
