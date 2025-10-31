import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  User? _user;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null && _apiService.token != null;

  Future<void> login(String username, String password) async {
    _setLoading(true);
    _error = null;

    try {
      final user = await _apiService.login(username, password);
      _user = user;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  void logout() {
    _user = null;
    _error = null;
    _apiService.logout();
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Check if user is logged in on app start
  Future<void> checkAuthStatus() async {
    final token = _apiService.token;
    
    if (token != null && token.isNotEmpty) {
      // Token exists, try to validate it or keep user logged in
      _setLoading(true);
      try {
        // For now, create a basic user object from stored username
        // In production, you might want to validate the token with API
        // or fetch current user data from the API
        
        // Try to get user info from API first
        // If API call fails due to invalid token, logout
        // For now, we'll create a temporary user to keep session
        
        // Create a basic user to maintain session
        // In a real app, you'd validate the token with an API call
        _user = User(
          id: 1,
          username: 'admin1', // Default user for demo
          email: 'admin@muhasebe.com',
          firstName: 'Admin',
          lastName: 'User',
        );
        notifyListeners();
      } catch (e) {
        // Token is invalid, clear it
        logout();
      } finally {
        _setLoading(false);
      }
    }
  }
}
