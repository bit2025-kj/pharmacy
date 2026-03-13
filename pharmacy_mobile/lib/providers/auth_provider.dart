import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/network/api_client.dart';
import '../data/models/user_model.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  bool _isLoading = true;
  final ApiClient _apiClient = ApiClient();

  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;

  bool get isAdmin => _user?.role == 'admin';
  bool get isPharmacien => _user?.role == 'pharmacien';
  bool get isCaissier => _user?.role == 'caissier';

  Future<void> checkAuthStatus() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('accessToken');

      if (token != null) {
        final response = await _apiClient.dio.get('/auth/me');
        _user = User.fromJson(response.data['data']);
      } else {
        _user = null;
      }
    } catch (e) {
      _user = null;
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> login(String email, String password) async {
  _isLoading = true;
  notifyListeners();

  try {
    final response = await _apiClient.dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });

    final data = response.data['data'];
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('accessToken', data['accessToken']);
    await prefs.setString('refreshToken', data['refreshToken']);
    
    _user = User.fromJson(data['user']);
  } catch (e) {
    _user = null;
    throw Exception('Échec de la connexion');
  } finally {
    _isLoading = false;
    notifyListeners(); // 🔑 essentiel pour GoRouter
  }
}
  Future<void> logout() async {
    try {
      await _apiClient.dio.post('/auth/logout');
    } catch (_) {}
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    _user = null;
    notifyListeners();
  }
}
