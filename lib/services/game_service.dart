import 'package:flutter/foundation.dart';
import 'package:the_game_award/models/game.dart';
import 'package:the_game_award/services/database_service.dart';

class GameService {
  final DatabaseService _db = DatabaseService.instance;

  Future<Game?> createGame(Game game) async {
    try {
      final db = await _db.database;
      final id = await db.insert('game', game.toJson());
      
      for (final genreId in game.genreIds) {
        await db.insert('game_genre', {
          'game_id': id,
          'genre_id': genreId,
        });
      }
      
      return game.copyWith(id: id);
    } catch (e) {
      debugPrint('Error creating game: $e');
      return null;
    }
  }

  Future<List<Game>> getAllGames() async {
    try {
      final db = await _db.database;
      final result = await db.query('game', orderBy: 'name ASC');
      
      final games = <Game>[];
      for (final json in result) {
        final gameId = json['id'] as int;
        final genreIds = await _getGameGenres(gameId);
        games.add(Game.fromJson({...json, 'genre_ids': genreIds}));
      }
      
      return games;
    } catch (e) {
      debugPrint('Error getting all games: $e');
      return [];
    }
  }

  Future<Game?> getGameById(int id) async {
    try {
      final db = await _db.database;
      final result = await db.query(
        'game',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (result.isNotEmpty) {
        final genreIds = await _getGameGenres(id);
        return Game.fromJson({...result.first, 'genre_ids': genreIds});
      }
      return null;
    } catch (e) {
      debugPrint('Error getting game by id: $e');
      return null;
    }
  }

  Future<List<int>> _getGameGenres(int gameId) async {
    try {
      final db = await _db.database;
      final result = await db.query(
        'game_genre',
        where: 'game_id = ?',
        whereArgs: [gameId],
      );
      return result.map((row) => row['genre_id'] as int).toList();
    } catch (e) {
      debugPrint('Error getting game genres: $e');
      return [];
    }
  }

  Future<bool> updateGame(Game game) async {
    try {
      final db = await _db.database;
      await db.update(
        'game',
        game.toJson(),
        where: 'id = ?',
        whereArgs: [game.id],
      );

      await db.delete(
        'game_genre',
        where: 'game_id = ?',
        whereArgs: [game.id],
      );

      for (final genreId in game.genreIds) {
        await db.insert('game_genre', {
          'game_id': game.id,
          'genre_id': genreId,
        });
      }

      return true;
    } catch (e) {
      debugPrint('Error updating game: $e');
      return false;
    }
  }

  Future<bool> deleteGame(int id) async {
    try {
      final db = await _db.database;
      await db.delete(
        'game',
        where: 'id = ?',
        whereArgs: [id],
      );
      return true;
    } catch (e) {
      debugPrint('Error deleting game: $e');
      return false;
    }
  }

  Future<List<Game>> searchGames({
    String? keyword,
    int? genreId,
  }) async {
    try {
      final db = await _db.database;
      
      if (genreId != null) {
        final result = await db.rawQuery('''
          SELECT DISTINCT g.* FROM game g
          INNER JOIN game_genre gg ON g.id = gg.game_id
          WHERE gg.genre_id = ?
          ORDER BY g.name ASC
        ''', [genreId]);
        
        final games = <Game>[];
        for (final json in result) {
          final gameId = json['id'] as int;
          final genreIds = await _getGameGenres(gameId);
          games.add(Game.fromJson({...json, 'genre_ids': genreIds}));
        }
        return games;
      }
      
      if (keyword != null && keyword.isNotEmpty) {
        final result = await db.query(
          'game',
          where: 'name LIKE ? OR description LIKE ?',
          whereArgs: ['%$keyword%', '%$keyword%'],
          orderBy: 'name ASC',
        );
        
        final games = <Game>[];
        for (final json in result) {
          final gameId = json['id'] as int;
          final genreIds = await _getGameGenres(gameId);
          games.add(Game.fromJson({...json, 'genre_ids': genreIds}));
        }
        return games;
      }
      
      return await getAllGames();
    } catch (e) {
      debugPrint('Error searching games: $e');
      return [];
    }
  }
}
