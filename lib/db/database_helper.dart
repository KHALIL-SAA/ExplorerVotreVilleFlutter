import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/city.dart';
import '../models/place.dart';
import '../models/comment.dart';
import '../models/weather.dart';

class DatabaseHelper {
  // SINGLETON PATTERN
  static final DatabaseHelper instance = DatabaseHelper._internal();
  
  DatabaseHelper._internal();
  
  static Database? _database;

  // CONFIGURATION DE LA BASE DE DONNÉES
  static const String _databaseName = 'explorez_votre_ville.db';
  
  static const int _databaseVersion = 1;
  
  static const String tableCity = 'cities';
  static const String tablePlace = 'places';
  static const String tableComment = 'comments';

  // OBTENIR LA BASE DE DONNÉES
  Future<Database> get database async {
    if (_database != null) return _database!;
    
    // Sinon, on l'initialise
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path;
    
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      final dir = await getApplicationDocumentsDirectory();
      path = join(dir.path, _databaseName);
    } else {
      path = join(await getDatabasesPath(), _databaseName);
    }
    
    DatabaseFactory factory;
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      factory = databaseFactoryFfi;
    } else {
      factory = databaseFactory;
    }
    
    // Ouvrir (ou créer) la base de données
    return await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: _databaseVersion,
        onCreate: _onCreate,  // Fonction appelée lors de la création
      ),
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // TABLE CITIES (Villes)
    await db.execute('''
      CREATE TABLE $tableCity (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        country TEXT,
        isFavorite INTEGER NOT NULL DEFAULT 0,
        isPinned INTEGER NOT NULL DEFAULT 0
      )
    ''');
    // Explication des types SQL :
    // - INTEGER : nombre entier
    // - TEXT : chaîne de caractères
    // - REAL : nombre décimal (double)
    // - PRIMARY KEY : identifiant unique

    // TABLE PLACES (Lieux)
    await db.execute('''
      CREATE TABLE $tablePlace (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        cityId INTEGER NOT NULL,
        title TEXT NOT NULL,
        description TEXT,
        category TEXT NOT NULL,
        imageUrl TEXT,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        address TEXT,
        rating REAL NOT NULL DEFAULT 0.0,
        isFavorite INTEGER NOT NULL DEFAULT 0,
        createdAt INTEGER NOT NULL,
        phone TEXT,
        website TEXT,
        openingHours TEXT,
        FOREIGN KEY (cityId) REFERENCES $tableCity (id) ON DELETE CASCADE
      )
    ''');

    // TABLE COMMENTS (Commentaires)
    await db.execute('''
      CREATE TABLE $tableComment (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        placeId INTEGER NOT NULL,
        content TEXT NOT NULL,
        rating REAL,
        createdAt INTEGER NOT NULL,
        FOREIGN KEY (placeId) REFERENCES $tablePlace (id) ON DELETE CASCADE
      )
    ''');
  }

  // CREATE - Insérer une ville
  Future<int> insertCity(City city) async {
    if (kIsWeb) {
      // Sur le web, générer un ID fictif
      return DateTime.now().millisecondsSinceEpoch ~/ 1000;
    }
    
    final db = await database;
    
    return await db.insert(
      tableCity,
      city.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // READ - Lire les villes
  Future<List<City>> getAllCities() async {
    if (kIsWeb) {
      return [];
    }
    
    final db = await database;
    
    final List<Map<String, dynamic>> maps = await db.query(tableCity);
    
    return List.generate(maps.length, (index) {
      return City.fromMap(maps[index]);
    });
  }
  
  Future<City?> getCityById(int id) async {
    if (kIsWeb) {
      return null;
    }
    
    final db = await database;
    
    final List<Map<String, dynamic>> maps = await db.query(
      tableCity,
      where: 'id = ?',       // Le ? sera remplacé par la valeur dans whereArgs
      whereArgs: [id],       // Valeur sécurisée (évite l'injection SQL)
    );
    
    if (maps.isEmpty) {
      return null;
    }
    
    return City.fromMap(maps.first);
  }
  
  Future<List<City>> getFavoriteCities() async {
    final db = await database;
    
    final List<Map<String, dynamic>> maps = await db.query(
      tableCity,
      where: 'isFavorite = ?',
      whereArgs: [1],  // 1 = true en SQLite
    );
    
    return List.generate(maps.length, (index) {
      return City.fromMap(maps[index]);
    });
  }

  // UPDATE - Mettre à jour une ville
  Future<int> updateCity(City city) async {
    final db = await database;
    
    return await db.update(
      tableCity,
      city.toMap(),
      where: 'id = ?',
      whereArgs: [city.id],
    );
  }

  // DELETE - Supprimer une ville
  Future<int> deleteCity(int id) async {
    final db = await database;
    
    return await db.delete(
      tableCity,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> insertPlace(Place place) async {
    final db = await database;
    
    return await db.insert(
      tablePlace,
      place.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Place>> getPlacesByCity(int cityId) async {
    final db = await database;
    
    final List<Map<String, dynamic>> maps = await db.query(
      tablePlace,
      where: 'cityId = ?',
      whereArgs: [cityId],
      orderBy: 'createdAt DESC',  // Les plus récents en premier
    );
    
    return List.generate(maps.length, (index) {
      return Place.fromMap(maps[index]);
    });
  }

  Future<Place?> getPlaceById(int id) async {
    final db = await database;
    
    final List<Map<String, dynamic>> maps = await db.query(
      tablePlace,
      where: 'id = ?',
      whereArgs: [id],
    );
    
    if (maps.isEmpty) {
      return null;
    }
    
    return Place.fromMap(maps.first);
  }

  Future<List<Place>> getFavoritePlaces(int cityId) async {
    final db = await database;
    
    final List<Map<String, dynamic>> maps = await db.query(
      tablePlace,
      where: 'cityId = ? AND isFavorite = ?',
      whereArgs: [cityId, 1],
    );
    
    return List.generate(maps.length, (index) {
      return Place.fromMap(maps[index]);
    });
  }

  Future<int> updatePlace(Place place) async {
    final db = await database;
    
    return await db.update(
      tablePlace,
      place.toMap(),
      where: 'id = ?',
      whereArgs: [place.id],
    );
  }

  Future<int> deletePlace(int id) async {
    final db = await database;
    
    return await db.delete(
      tablePlace,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> insertComment(Comment comment) async {
    final db = await database;
    
    return await db.insert(
      tableComment,
      comment.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Comment>> getCommentsByPlace(int placeId) async {
    final db = await database;
    
    final List<Map<String, dynamic>> maps = await db.query(
      tableComment,
      where: 'placeId = ?',
      whereArgs: [placeId],
      orderBy: 'createdAt DESC',
    );
    
    return List.generate(maps.length, (index) {
      return Comment.fromMap(maps[index]);
    });
  }

  Future<int> updateComment(Comment comment) async {
    final db = await database;
    
    return await db.update(
      tableComment,
      comment.toMap(),
      where: 'id = ?',
      whereArgs: [comment.id],
    );
  }

  Future<int> deleteComment(int id) async {
    final db = await database;
    
    return await db.delete(
      tableComment,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // MÉTHODES UTILITAIRES
  Future<void> clearAll() async {
    final db = await database;
    
    try {
      // Supprimer tous les commentaires
      await db.delete(tableComment);
      
      // Supprimer tous les lieux
      await db.delete(tablePlace);
      
      // Supprimer toutes les villes
      await db.delete(tableCity);
      
    } catch (e) {
      rethrow;
    }
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
