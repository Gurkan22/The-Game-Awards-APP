import 'package:flutter/foundation.dart';
import 'package:the_game_award/models/user.dart';
import 'package:the_game_award/services/user_service.dart';

class AuthProvider extends ChangeNotifier {
  final UserService _userService = UserService();
  User? _currentUser;
  bool _isLoading = false;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get isRegularUser => _currentUser?.isRegularUser ?? false;

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    final user = await _userService.login(email, password);

    _isLoading = false;
    if (user != null) {
      _currentUser = user;
      notifyListeners();
      return true;
    }

    notifyListeners();
    return false;
  }

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<bool> register(
      String name, String email, String password, bool isAdmin) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final user = User(
      name: name,
      email: email,
      password: password,
      role: isAdmin ? 0 : 1,
    );

    final result = await _userService.register(user);

    _isLoading = false;
    if (result['success'] == true) {
      _currentUser = result['user'] as User;
      notifyListeners();
      return true;
    }

    _errorMessage = result['message'] as String?;
    notifyListeners();
    return false;
  }

  void continueAsGuest() {
    _currentUser = null;
    notifyListeners();
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}
