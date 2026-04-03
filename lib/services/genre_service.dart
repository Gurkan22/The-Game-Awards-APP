import 'package:flutter/foundation.dart';
import 'package:the_game_award/models/genre.dart';
import 'package:the_game_award/services/database_service.dart';

class GenreService {
  final DatabaseService _db = DatabaseService.instance;

  Future<Genre?> createGenre(Genre genre) async {
    try {
      final db = await _db.database;
      final id = await db.insert('genre', genre.toJson());
      return genre.copyWith(id: id);
    } catch (e) {
      debugPrint('Error creating genre: $e');
      return null;
    }
  }

  Future<List<Genre>> getAllGenres() async {
    try {
      final db = await _db.database;
      final result = await db.query('genre', orderBy: 'name ASC');
      return result.map((json) => Genre.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Error getting all genres: $e');
      return [];
    }
  }

  Future<Genre?> getGenreById(int id) async {
    try {
      final db = await _db.database;
      final result = await db.query('genre', where: 'id = ?', whereArgs: [id]);

      if (result.isNotEmpty) {
        return Genre.fromJson(result.first);
      }
      return null;
    } catch (e) {
      debugPrint('Error getting genre by id: $e');
      return null;
    }
  }

  Future<bool> updateGenre(Genre genre) async {
    try {
      final db = await _db.database;
      await db.update(
        'genre',
        genre.toJson(),
        where: 'id = ?',
        whereArgs: [genre.id],
      );
      return true;
    } catch (e) {
      debugPrint('Error updating genre: $e');
      return false;
    }
  }

  Future<bool> deleteGenre(int id) async {
    try {
      final db = await _db.database;
      await db.delete('genre', where: 'id = ?', whereArgs: [id]);
      return true;
    } catch (e) {
      debugPrint('Error deleting genre: $e');
      return false;
    }
  }

  Future<void> initializeDefaultGenres() async {
    try {
      final genres = await getAllGenres();
      if (genres.isEmpty) {
        final defaultGenres = [
          'Action',
          'Adventure',
          'Racing',
          'Indie',
          'Fighting',
          'Metroidvania',
          'Open World',
          'Platform',
          'Rogue-like',
          'RPG',
          'Survival Horror',
        ];

        for (final genreName in defaultGenres) {
          await createGenre(Genre(name: genreName));
        }
        debugPrint('Default genres initialized');
      }
    } catch (e) {
      debugPrint('Error initializing default genres: $e');
    }
  }
}
