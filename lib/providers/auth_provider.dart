import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService;
  UserModel? _currentUser;
  String? _token;
  bool _isLoading = false;
  String? _errorMessage;

  AuthProvider(this._authService);

  UserModel? get currentUser => _currentUser;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _token != null && _currentUser != null;

  // Initialize and verify cached token
  Future<void> checkAuth() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedToken = prefs.getString(AppConstants.keyToken);
      
      if (cachedToken != null && cachedToken.isNotEmpty) {
        _token = cachedToken;
        final user = await _authService.getMe();
        if (user != null) {
          _currentUser = user;
          // Refresh user data cache
          await prefs.setString(AppConstants.keyUserRole, user.role);
          await prefs.setString(AppConstants.keyUserData, json.encode(user.toJson()));
        } else {
          // Token invalid, clear cache
          await _clearCache();
        }
      }
    } catch (_) {
      await _clearCache();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _authService.login(email, password);

    if (result['success'] == true) {
      _token = result['token'];
      _currentUser = result['user'];

      // Save to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.keyToken, _token!);
      await prefs.setString(AppConstants.keyUserRole, _currentUser!.role);
      await prefs.setString(AppConstants.keyUserData, json.encode(_currentUser!.toJson()));

      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      _errorMessage = result['message'];
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    required String phone,
    required String address,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _authService.register(
      name: name,
      email: email,
      password: password,
      passwordConfirmation: passwordConfirmation,
      phone: phone,
      address: address,
    );

    if (result['success'] == true) {
      _token = result['token'];
      _currentUser = result['user'];

      // Save to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.keyToken, _token!);
      await prefs.setString(AppConstants.keyUserRole, _currentUser!.role);
      await prefs.setString(AppConstants.keyUserData, json.encode(_currentUser!.toJson()));

      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      _errorMessage = result['message'];
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> resetPassword({
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _authService.resetPassword(
      email: email,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );

    _isLoading = false;
    _errorMessage = result['success'] == false ? result['message'] : null;
    notifyListeners();
    return result['success'] == true;
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    await _authService.logout();
    await _clearCache();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _clearCache() async {
    _token = null;
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.keyToken);
    await prefs.remove(AppConstants.keyUserRole);
    await prefs.remove(AppConstants.keyUserData);
  }
}
