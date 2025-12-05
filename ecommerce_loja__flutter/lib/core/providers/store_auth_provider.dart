import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StoreUser {
  final String id;
  final String name;
  final String email;

  StoreUser({required this.id, required this.name, required this.email});

  factory StoreUser.fromJson(Map<String, dynamic> json) {
    return StoreUser(
      id: json['id'],
      name: json['name'],
      email: json['email'],
    );
  }
}

class StoreAuthProvider extends ChangeNotifier {
  String? _token;
  StoreUser? _user;
  bool _isLoading = true;

  String? get token => _token;
  StoreUser? get user => _user;
  bool get isAuthenticated => _token != null;
  bool get isLoading => _isLoading;

  StoreAuthProvider() {
    _tryAutoLogin();
  }

  Future<void> login(Map<String, dynamic> apiResponse) async {
    _token = apiResponse['token'];
    _user = StoreUser.fromJson(apiResponse['user']);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('storeToken', _token!);
    await prefs.setString('storeUserId', _user!.id);
    await prefs.setString('storeUserName', _user!.name);
    await prefs.setString('storeUserEmail', _user!.email);

    notifyListeners();
  }

  Future<void> _tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey('storeToken')) {
      _token = prefs.getString('storeToken');
      _user = StoreUser(
        id: prefs.getString('storeUserId')!,
        name: prefs.getString('storeUserName')!,
        email: prefs.getString('storeUserEmail')!,
      );
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> logout() async {
    _token = null;
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('storeToken');
    await prefs.remove('storeUserId');
    await prefs.remove('storeUserName');
    await prefs.remove('storeUserEmail');
    notifyListeners();
  }
}
