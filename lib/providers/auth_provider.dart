import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  User? _user;
  String? _token;
  bool _isLoading = false;
  bool _isLoggedIn = false;

  User? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;

  // Check authentication status on app start
  Future<void> checkAuthStatus() async {
    _isLoading = true;
    notifyListeners();

    try {
      final isLoggedIn = await AuthService.isLoggedIn();
      if (isLoggedIn) {
        final isExpired = await AuthService.isTokenExpired();
        if (!isExpired) {
          _user = await AuthService.getStoredUser();
          _token = await AuthService.getStoredToken();
          _isLoggedIn = true;
        } else {
          await logout();
        }
      }
    } catch (e) {
      print('Error checking auth status: $e');
      await logout();
    }

    _isLoading = false;
    notifyListeners();
  }

  // Login user
  Future<bool> login(String username, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final loginResponse = await AuthService.login(username, password);
      _user = loginResponse.user;
      _token = loginResponse.token;
      _isLoggedIn = true;

      // Debug: Print login response details
      print('Login successful - Debug Info:');
      print('Raw login response: ${loginResponse.toMap()}');
      print('User object: ${_user?.toMap()}');

      _isLoading = false;

      // Force multiple notifications to ensure UI updates
      notifyListeners();
      await Future.delayed(const Duration(milliseconds: 100));
      notifyListeners();

      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Register user
  Future<bool> register({
    required String username,
    required String email,
    required String password,
    required String fullName,
    String? phone,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      await AuthService.register(
        username: username,
        email: email,
        password: password,
        fullName: fullName,
        phone: phone,
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Logout user
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await AuthService.logout();
      _user = null;
      _token = null;
      _isLoggedIn = false;
    } catch (e) {
      print('Error during logout: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // Update user profile
  Future<bool> updateProfile({
    String? fullName,
    String? phone,
    String? email,
  }) async {
    if (_user == null) return false;

    _isLoading = true;
    notifyListeners();

    try {
      final updatedUser = await AuthService.updateProfile(
        userId: _user!.userId,
        fullName: fullName,
        phone: phone,
        email: email,
      );
      
      _user = updatedUser;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }
}
