import 'package:flutter/foundation.dart';
import 'package:the_game_award/models/user.dart';
import 'package:the_game_award/services/database_service.dart';

class UserService {
  final DatabaseService _db = DatabaseService.instance;

  Future<User?> login(String email, String password) async {
    try {
      final db = await _db.database;
      final result = await db.query(
        'user',
        where: 'email = ? AND password = ?',
        whereArgs: [email, password],
      );

      if (result.isNotEmpty) {
        return User.fromJson(result.first);
      }
      return null;
    } catch (e) {
      debugPrint('Error during login: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>> register(User user) async {
    try {
      final db = await _db.database;

      final existing = await db.query(
        'user',
        where: 'email = ?',
        whereArgs: [user.email],
      );

      if (existing.isNotEmpty) {
        debugPrint('User with email ${user.email} already exists');
        return {'success': false, 'message': 'Este email já está cadastrado'};
      }

      final id = await db.insert('user', user.toJson());
      return {'success': true, 'user': user.copyWith(id: id)};
    } catch (e) {
      debugPrint('Error during registration: $e');
      return {'success': false, 'message': 'Erro ao criar conta: $e'};
    }
  }

  Future<User?> getUserById(int id) async {
    try {
      final db = await _db.database;
      final result = await db.query(
        'user',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (result.isNotEmpty) {
        return User.fromJson(result.first);
      }
      return null;
    } catch (e) {
      debugPrint('Error getting user by id: $e');
      return null;
    }
  }

  Future<List<User>> getAllUsers() async {
    try {
      final db = await _db.database;
      final result = await db.query('user');
      return result.map((json) => User.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Error getting all users: $e');
      return [];
    }
  }

  Future<bool> updateUser(User user) async {
    try {
      final db = await _db.database;
      await db.update(
        'user',
        user.toJson(),
        where: 'id = ?',
        whereArgs: [user.id],
      );
      return true;
    } catch (e) {
      debugPrint('Error updating user: $e');
      return false;
    }
  }

  Future<bool> deleteUser(int id) async {
    try {
      final db = await _db.database;
      await db.delete(
        'user',
        where: 'id = ?',
        whereArgs: [id],
      );
      return true;
    } catch (e) {
      debugPrint('Error deleting user: $e');
      return false;
    }
  }
}
