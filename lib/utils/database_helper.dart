import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:tasks/models/news_item.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  static bool _isInitializing = false;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    
    // Prevent multiple simultaneous initializations
    if (_isInitializing) {
      // Wait for initialization to complete
      while (_isInitializing) {
        await Future.delayed(const Duration(milliseconds: 50));
      }
      if (_database != null) return _database!;
    }
    
    _isInitializing = true;
    try {
      _database = await _initDB('favourites.db');
      return _database!;
    } finally {
      _isInitializing = false;
    }
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const textTypeNullable = 'TEXT';

    await db.execute('''
      CREATE TABLE favourites (
        id $idType,
        title $textType,
        description $textTypeNullable,
        imageUrl $textTypeNullable,
        createdAt $textType
      )
    ''');
  }

  // Add favourite
  Future<NewsItem> addFavourite(NewsItem newsItem) async {
    final db = await database;
    final id = await db.insert('favourites', newsItem.toMap());
    return newsItem.copyWith(id: id);
  }

  // Get all favourites
  Future<List<NewsItem>> getAllFavourites() async {
    final db = await database;
    const orderBy = 'createdAt DESC';
    final result = await db.query('favourites', orderBy: orderBy);
    return result.map((json) => NewsItem.fromMap(json)).toList();
  }

  // Check if item is favourite
  Future<bool> isFavourite(String title) async {
    final db = await database;
    final result = await db.query(
      'favourites',
      where: 'title = ?',
      whereArgs: [title],
    );
    return result.isNotEmpty;
  }

  // Get favourite by title
  Future<NewsItem?> getFavouriteByTitle(String title) async {
    final db = await database;
    final result = await db.query(
      'favourites',
      where: 'title = ?',
      whereArgs: [title],
    );
    
    if (result.isNotEmpty) {
      return NewsItem.fromMap(result.first);
    }
    return null;
  }

  // Remove favourite by title
  Future<int> removeFavouriteByTitle(String title) async {
    final db = await database;
    return await db.delete(
      'favourites',
      where: 'title = ?',
      whereArgs: [title],
    );
  }

  // Remove favourite by id
  Future<int> removeFavourite(int id) async {
    final db = await database;
    return await db.delete(
      'favourites',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Clear all favourites
  Future<int> clearAllFavourites() async {
    final db = await database;
    return await db.delete('favourites');
  }

  // Close database
  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
