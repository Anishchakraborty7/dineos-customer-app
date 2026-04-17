import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/restaurant.dart';
import '../models/menu.dart';
import '../config/theme.dart';

class AppProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  Restaurant? _restaurant;
  List<MenuCategory> _categories = [];
  AppTheme _theme = AppTheme();
  bool _loading = true;
  String? _error;

  Restaurant? get restaurant => _restaurant;
  List<MenuCategory> get categories => _categories;
  AppTheme get theme => _theme;
  bool get loading => _loading;
  String? get error => _error;

  List<MenuItem> get allItems =>
      _categories.expand((c) => c.items).toList();

  List<MenuItem> get featuredItems =>
      allItems.where((i) => i.isFeatured).toList();

  Future<void> loadApp() async {
    _loading = true;
    _error = null;
    
    try {
      await _api.loadToken();
      final [configRes, menuRes] = await Future.wait([
        _api.getConfig(),
        _api.getMenu(),
      ]);

      _restaurant = Restaurant.fromJson(configRes['data']);

      final primary   = _hexColor(_restaurant!.primaryColor,   const Color(0xFFE63946));
      final secondary = _hexColor(_restaurant!.secondaryColor,  const Color(0xFF1D3557));
      _theme = AppTheme(primary: primary, secondary: secondary);

      final cats = menuRes['data']['categories'] as List;
      _categories = cats.map((c) => MenuCategory.fromJson(c)).toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Color _hexColor(String hex, Color fallback) {
    try {
      final h = hex.replaceAll('#', '');
      return Color(int.parse('FF$h', radix: 16));
    } catch (_) { return fallback; }
  }
}
