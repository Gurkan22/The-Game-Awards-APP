import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:flutter/foundation.dart';

class DatabaseService {
  static Database? _database;
  static final DatabaseService instance = DatabaseService._();

  DatabaseService._();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'game_awards.db');

    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE user(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name VARCHAR NOT NULL,
        email VARCHAR NOT NULL UNIQUE,
        password VARCHAR NOT NULL,
        role INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE genre(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name VARCHAR NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE game(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        name VARCHAR NOT NULL UNIQUE,
        description TEXT NOT NULL,
        release_date VARCHAR NOT NULL,
        image_url TEXT,
        FOREIGN KEY(user_id) REFERENCES user(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE game_genre(
        game_id INTEGER NOT NULL,
        genre_id INTEGER NOT NULL,
        FOREIGN KEY(game_id) REFERENCES game(id) ON DELETE CASCADE,
        FOREIGN KEY(genre_id) REFERENCES genre(id) ON DELETE CASCADE,
        PRIMARY KEY(game_id, genre_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE category(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        title VARCHAR NOT NULL,
        description TEXT,
        date VARCHAR NOT NULL,
        FOREIGN KEY(user_id) REFERENCES user(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE category_game(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category_id INTEGER NOT NULL,
        game_id INTEGER NOT NULL,
        FOREIGN KEY(category_id) REFERENCES category(id) ON DELETE CASCADE,
        FOREIGN KEY(game_id) REFERENCES game(id) ON DELETE CASCADE,
        UNIQUE(category_id, game_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE user_vote(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        category_id INTEGER NOT NULL,
        vote_game_id INTEGER NOT NULL,
        FOREIGN KEY(user_id) REFERENCES user(id) ON DELETE CASCADE,
        FOREIGN KEY(category_id) REFERENCES category(id) ON DELETE CASCADE,
        FOREIGN KEY(vote_game_id) REFERENCES game(id) ON DELETE CASCADE,
        UNIQUE(user_id, category_id)
      )
    ''');

    debugPrint('Database tables created successfully');
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }

  Future<void> resetDatabase() async {
    final db = await database;
    await db.delete('user_vote');
    await db.delete('category_game');
    await db.delete('game_genre');
    await db.delete('category');
    await db.delete('game');
    await db.delete('genre');
    await db.delete('user');
    debugPrint('Database reset completed');
  }
}
