import 'package:flutter/foundation.dart';
import 'package:the_game_award/models/category.dart' as model;
import 'package:the_game_award/models/game.dart';
import 'package:the_game_award/services/database_service.dart';
import 'package:the_game_award/services/game_service.dart';

class CategoryService {
  final DatabaseService _db = DatabaseService.instance;
  final GameService _gameService = GameService();

  Future<model.Category?> createCategory(model.Category category) async {
    try {
      final db = await _db.database;
      final id = await db.insert('category', category.toJson());
      return category.copyWith(id: id);
    } catch (e) {
      debugPrint('Error creating category: $e');
      return null;
    }
  }

  Future<List<model.Category>> getAllCategories({bool activeOnly = false}) async {
    try {
      final db = await _db.database;
      final result = await db.query('category', orderBy: 'date DESC');
      final categories = result.map((json) => model.Category.fromJson(json)).toList();
      
      if (activeOnly) {
        return categories.where((cat) => cat.isActive).toList();
      }
      
      return categories;
    } catch (e) {
      debugPrint('Error getting all categories: $e');
      return [];
    }
  }

  Future<model.Category?> getCategoryById(int id) async {
    try {
      final db = await _db.database;
      final result = await db.query(
        'category',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (result.isNotEmpty) {
        return model.Category.fromJson(result.first);
      }
      return null;
    } catch (e) {
      debugPrint('Error getting category by id: $e');
      return null;
    }
  }

  Future<bool> updateCategory(model.Category category) async {
    try {
      final db = await _db.database;
      await db.update(
        'category',
        category.toJson(),
        where: 'id = ?',
        whereArgs: [category.id],
      );
      return true;
    } catch (e) {
      debugPrint('Error updating category: $e');
      return false;
    }
  }

  Future<bool> deleteCategory(int id) async {
    try {
      final db = await _db.database;
      await db.delete(
        'category',
        where: 'id = ?',
        whereArgs: [id],
      );
      return true;
    } catch (e) {
      debugPrint('Error deleting category: $e');
      return false;
    }
  }

  Future<bool> addGameToCategory(int categoryId, int gameId) async {
    try {
      final db = await _db.database;
      await db.insert('category_game', {
        'category_id': categoryId,
        'game_id': gameId,
      });
      return true;
    } catch (e) {
      debugPrint('Error adding game to category: $e');
      return false;
    }
  }

  Future<bool> removeGameFromCategory(int categoryId, int gameId) async {
    try {
      final db = await _db.database;
      await db.delete(
        'category_game',
        where: 'category_id = ? AND game_id = ?',
        whereArgs: [categoryId, gameId],
      );
      return true;
    } catch (e) {
      debugPrint('Error removing game from category: $e');
      return false;
    }
  }

  Future<List<Game>> getCategoryGames(int categoryId) async {
    try {
      final db = await _db.database;
      final result = await db.rawQuery('''
        SELECT g.* FROM game g
        INNER JOIN category_game cg ON g.id = cg.game_id
        WHERE cg.category_id = ?
        ORDER BY g.name ASC
      ''', [categoryId]);

      final games = <Game>[];
      for (final json in result) {
        final game = await _gameService.getGameById(json['id'] as int);
        if (game != null) {
          games.add(game);
        }
      }
      return games;
    } catch (e) {
      debugPrint('Error getting category games: $e');
      return [];
    }
  }

  Future<Map<int, int>> getCategoryVoteCounts(int categoryId) async {
    try {
      final db = await _db.database;
      final result = await db.rawQuery('''
        SELECT vote_game_id, COUNT(*) as vote_count
        FROM user_vote
        WHERE category_id = ?
        GROUP BY vote_game_id
        ORDER BY vote_count DESC
      ''', [categoryId]);

      final voteCounts = <int, int>{};
      for (final row in result) {
        voteCounts[row['vote_game_id'] as int] = row['vote_count'] as int;
      }
      return voteCounts;
    } catch (e) {
      debugPrint('Error getting category vote counts: $e');
      return {};
    }
  }
}
