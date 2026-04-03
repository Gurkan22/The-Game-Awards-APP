import 'package:flutter/foundation.dart';
import 'package:the_game_award/models/vote.dart';
import 'package:the_game_award/services/database_service.dart';

class VoteService {
  final DatabaseService _db = DatabaseService.instance;

  Future<Vote?> vote(int userId, int categoryId, int gameId) async {
    try {
      final db = await _db.database;
      
      final existing = await db.query(
        'user_vote',
        where: 'user_id = ? AND category_id = ?',
        whereArgs: [userId, categoryId],
      );

      if (existing.isNotEmpty) {
        await db.update(
          'user_vote',
          {'vote_game_id': gameId},
          where: 'user_id = ? AND category_id = ?',
          whereArgs: [userId, categoryId],
        );
        return Vote.fromJson(existing.first).copyWith(voteGameId: gameId);
      } else {
        final vote = Vote(
          userId: userId,
          categoryId: categoryId,
          voteGameId: gameId,
        );
        final id = await db.insert('user_vote', vote.toJson());
        return vote.copyWith(id: id);
      }
    } catch (e) {
      debugPrint('Error voting: $e');
      return null;
    }
  }

  Future<bool> removeVote(int userId, int categoryId) async {
    try {
      final db = await _db.database;
      await db.delete(
        'user_vote',
        where: 'user_id = ? AND category_id = ?',
        whereArgs: [userId, categoryId],
      );
      return true;
    } catch (e) {
      debugPrint('Error removing vote: $e');
      return false;
    }
  }

  Future<Vote?> getUserVoteForCategory(int userId, int categoryId) async {
    try {
      final db = await _db.database;
      final result = await db.query(
        'user_vote',
        where: 'user_id = ? AND category_id = ?',
        whereArgs: [userId, categoryId],
      );

      if (result.isNotEmpty) {
        return Vote.fromJson(result.first);
      }
      return null;
    } catch (e) {
      debugPrint('Error getting user vote: $e');
      return null;
    }
  }

  Future<List<Vote>> getUserVotes(int userId) async {
    try {
      final db = await _db.database;
      final result = await db.query(
        'user_vote',
        where: 'user_id = ?',
        whereArgs: [userId],
      );
      return result.map((json) => Vote.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Error getting user votes: $e');
      return [];
    }
  }

  Future<int> getGameVoteCount(int gameId, int categoryId) async {
    try {
      final db = await _db.database;
      final result = await db.rawQuery('''
        SELECT COUNT(*) as count
        FROM user_vote
        WHERE vote_game_id = ? AND category_id = ?
      ''', [gameId, categoryId]);

      if (result.isNotEmpty) {
        return result.first['count'] as int;
      }
      return 0;
    } catch (e) {
      debugPrint('Error getting game vote count: $e');
      return 0;
    }
  }
}
