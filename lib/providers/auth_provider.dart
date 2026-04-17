import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  Map<String, dynamic>? _customer;
  bool _loading = false;

  Map<String, dynamic>? get customer => _customer;
  bool get isLoggedIn => _api.isLoggedIn && _customer != null;
  bool get loading => _loading;
  String get customerName => _customer?['name'] ?? 'Guest';

  Future<void> init() async {
    await _api.loadToken();
    if (_api.isLoggedIn) {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString('customer_data');
      if (saved != null) _customer = jsonDecode(saved);
    }
    notifyListeners();
  }

  Future<void> login(String phone, String password) async {
    _loading = true; notifyListeners();
    try {
      final data = await _api.login(phone, password);
      _customer = data['customer'];
    } finally {
      _loading = false; notifyListeners();
    }
  }

  Future<void> signup(String phone, String password, {String? name, String? email}) async {
    _loading = true; notifyListeners();
    try {
      final data = await _api.signup(phone, password, name: name, email: email);
      _customer = data['customer'];
    } finally {
      _loading = false; notifyListeners();
    }
  }

  Future<void> logout() async {
    await _api.clearToken();
    _customer = null;
    notifyListeners();
  }

  Future<void> refreshProfile() async {
    if (!isLoggedIn) return;
    try {
      _customer = await _api.getProfile();
      notifyListeners();
    } catch (_) {}
  }
}
