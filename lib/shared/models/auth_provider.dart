import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/network/api_client.dart';
import '../../core/network/auth_service.dart';
import 'dart:convert';

class AuthProvider extends ChangeNotifier {
  bool _isLoading = false;
  bool _isAuthenticated = false;
  Map<String, dynamic>? _user;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  Map<String, dynamic>? get user => _user;
  String? get errorMessage => _errorMessage;
  String get userName => _user?['name'] ?? '';
  String get userEmail => _user?['email'] ?? '';

  // ── Tambahan: mirror dari hasActiveRoom() di blade ─────────
  // API login mengembalikan user object, cek field 'is_tenant'
  // atau 'has_active_room' sesuai response backend Anda
  bool get isTenant => _user?['is_tenant'] == true;

  String get userInitials {
    final name = userName;
    if (name.isEmpty) return 'U';
    final parts = name.split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.substring(0, 2).toUpperCase();
  }

  // Cek apakah sudah login
  Future<void> checkAuth() async {
    final hasToken = await ApiClient.hasToken();
    if (hasToken) {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user_data');
      if (userJson != null) {
        _user = jsonDecode(userJson);
        _isAuthenticated = true;
        notifyListeners();
      }
    }
  }

  // Login
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await AuthService.login(email: email, password: password);

    _isLoading = false;

    if (result['success']) {
      final data = result['data']['data'];
      final token = data['token'];
      final userData = data['user'];

      await ApiClient.saveToken(token);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_data', jsonEncode(userData));

      _user = userData;
      _isAuthenticated = true;
      notifyListeners();
    } else {
      _errorMessage = result['message'];
      notifyListeners();
    }

    return result;
  }

  // Register
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await AuthService.register(
      name: name,
      email: email,
      phone: phone,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );

    _isLoading = false;
    notifyListeners();

    return result;
  }

  // Verify OTP
  Future<Map<String, dynamic>> verifyOtp({
    required String email,
    required String otp,
  }) async {
    _isLoading = true;
    notifyListeners();

    final result = await AuthService.verifyOtp(email: email, otp: otp);

    _isLoading = false;
    notifyListeners();

    return result;
  }

  // Logout
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    await AuthService.logout();
    await ApiClient.deleteToken();

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_data');

    _isAuthenticated = false;
    _user = null;
    ApiClient.reset();

    _isLoading = false;
    notifyListeners();
  }

  // Update user data lokal
  void updateUser(Map<String, dynamic> userData) async {
    _user = {...?_user, ...userData};
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_data', jsonEncode(_user));
    notifyListeners();
  }
}