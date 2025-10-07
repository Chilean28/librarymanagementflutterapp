import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class AuthService {
  static const String baseUrl = "http://172.21.3.99/api4flutter/auth";
  
  // Login user
  static Future<LoginResponse> login(String username, String password) async {
    final url = Uri.parse("$baseUrl/login.php");
    
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          'username': username,
          'password': password,
        }),
      ).timeout(const Duration(seconds: 10));

    print('Response status: ${response.statusCode}');
    print('Response body: ${response.body}');
    
    if (response.statusCode == 200) {
      if (response.body.isEmpty) {
        throw Exception('Server returned empty response. Please check if the backend server is properly configured.');
      }
      
      try {
        final data = json.decode(response.body);
        final loginResponse = LoginResponse.fromMap(data);
        
        // Store token and user data locally
        await _storeUserData(loginResponse);
        
        return loginResponse;
      } catch (e) {
        throw Exception('Failed to parse server response: ${e.toString()}');
      }
    } else {
      if (response.body.isEmpty) {
        throw Exception('Server error (${response.statusCode}): No response from server. Please check your backend configuration.');
      }
      
      try {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Login failed with status ${response.statusCode}');
      } catch (e) {
        throw Exception('Server error (${response.statusCode}): ${response.body}');
      }
    }
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw Exception('Connection timeout. Please check if the server is running at $baseUrl');
      } else if (e.toString().contains('SocketException')) {
        throw Exception('Cannot connect to server. Please check your network connection and server status.');
      } else {
        rethrow;
      }
    }
  }

  // Register new user
  static Future<User> register({
    required String username,
    required String email,
    required String password,
    required String fullName,
    String? phone,
    String role = 'user',
  }) async {
    final url = Uri.parse("$baseUrl/register.php");
    
    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: json.encode({
        'username': username,
        'email': email,
        'password': password,
        'full_name': fullName,
        'phone': phone,
        'role': role,
      }),
    );

    if (response.statusCode == 201) {
      final data = json.decode(response.body);
      return User.fromMap(data['user']);
    } else {
      final errorData = json.decode(response.body);
      throw Exception(errorData['message'] ?? 'Registration failed');
    }
  }

  // Get user profile
  static Future<Map<String, dynamic>> getProfile(int userId) async {
    final url = Uri.parse("$baseUrl/profile.php?user_id=$userId");
    
    final response = await http.get(url);

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      final errorData = json.decode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to get profile');
    }
  }

  // Update user profile
  static Future<User> updateProfile({
    required int userId,
    String? fullName,
    String? phone,
    String? email,
  }) async {
    final url = Uri.parse("$baseUrl/profile.php?user_id=$userId");
    
    final body = <String, dynamic>{};
    if (fullName != null) body['full_name'] = fullName;
    if (phone != null) body['phone'] = phone;
    if (email != null) body['email'] = email;

    final response = await http.put(
      url,
      headers: {"Content-Type": "application/json"},
      body: json.encode(body),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return User.fromMap(data['user']);
    } else {
      final errorData = json.decode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to update profile');
    }
  }

  // Logout user
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // Check if user is logged in
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token') != null;
  }

  // Get stored user data
  static Future<User?> getStoredUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('user');
    
    if (userJson != null) {
      final userData = json.decode(userJson);
      return User.fromMap(userData);
    }
    return null;
  }

  // Get stored token
  static Future<String?> getStoredToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // Store user data locally
  static Future<void> _storeUserData(LoginResponse loginResponse) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', loginResponse.token);
    await prefs.setString('user', json.encode(loginResponse.user.toMap()));
    await prefs.setString('expires_at', loginResponse.expiresAt);
  }

  // Check if token is expired
  static Future<bool> isTokenExpired() async {
    final prefs = await SharedPreferences.getInstance();
    final expiresAt = prefs.getString('expires_at');
    
    if (expiresAt == null) return true;
    
    try {
      final expiryDate = DateTime.parse(expiresAt);
      return DateTime.now().isAfter(expiryDate);
    } catch (e) {
      return true;
    }
  }

  // Refresh token (if needed)
  static Future<void> refreshToken() async {
    // For now, just logout if token is expired
    // In production, you might want to implement token refresh
    if (await isTokenExpired()) {
      await logout();
    }
  }
}
