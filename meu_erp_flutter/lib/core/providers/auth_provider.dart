import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class User {
  final String id;
  final String email;
  final String name;
  final String role;

  User({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      email: json['email'],
      name: json['name'],
      role: json['role'],
    );
  }
}

class AuthProvider extends ChangeNotifier {
  String? _token;
  User? _user;
  bool _isLoading = true; // Verificação inicial de login automático

  String? get token => _token;
  User? get user => _user;
  bool get isAuthenticated => _token != null && _user != null;
  bool get isLoading => _isLoading;

  AuthProvider() {
    _tryAutoLogin();
  }

  Future<void> login(Map<String, dynamic> apiResponse) async {
    _token = apiResponse['token'];
    _user = User.fromJson(apiResponse['user']);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('authToken', _token!);
    await prefs.setString('userEmail', _user!.email);
    await prefs.setString('userName', _user!.name);
    await prefs.setString('userId', _user!.id);
    await prefs.setString('userRole', _user!.role);

    notifyListeners();
  }

  Future<void> _tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();

    if (prefs.containsKey('authToken')) {
      _token = prefs.getString('authToken');
      _user = User(
        id: prefs.getString('userId')!,
        email: prefs.getString('userEmail')!,
        name: prefs.getString('userName')!,
        role: prefs.getString('userRole')!,
      );
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> logout() async {
    _token = null;
    _user = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    notifyListeners();
  }
}
