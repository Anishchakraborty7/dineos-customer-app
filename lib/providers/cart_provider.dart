import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/menu.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];
  String _orderType = 'delivery';
  String? _tableNumber;
  String? _deliveryAddress;
  String? _notes;

  List<CartItem> get items => _items;
  String get orderType => _orderType;
  String? get tableNumber => _tableNumber;
  String? get deliveryAddress => _deliveryAddress;
  String? get notes => _notes;

  Future<void> loadCart(List<MenuItem> allItems) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString('cart_data');
      if (saved == null) return;

      final data = jsonDecode(saved) as Map<String, dynamic>;
      _orderType = data['order_type'] ?? 'delivery';
      _notes = data['notes'];
      _deliveryAddress = data['address'];

      final items = data['items'] as List? ?? [];
      _items.clear();
      for (var i in items) {
        final itemId = i['item_id']?.toString();
        final qty = i['quantity'] as int? ?? 1;
        final found = allItems.where((mi) => mi.itemId == itemId);
        if (found.isNotEmpty) {
          _items.add(CartItem(item: found.first, quantity: qty));
        }
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> saveCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = {
        'items': _items.map((i) => i.toOrderJson()).toList(),
        'order_type': _orderType,
        'notes': _notes,
        'address': _deliveryAddress,
      };
      await prefs.setString('cart_data', jsonEncode(data));
    } catch (_) {}
  }

  int get itemCount => _items.fold(0, (s, i) => s + i.quantity);
  double get subtotal => _items.fold(0, (s, i) => s + i.totalPrice);
  double get tax => double.parse((subtotal * 0.05).toStringAsFixed(2));
  double get deliveryFee => _orderType == 'delivery' ? 30.0 : 0.0;
  double get total => subtotal + tax + deliveryFee;
  bool get isEmpty => _items.isEmpty;

  int quantityOf(String itemId) {
    final found = _items.where((i) => i.item.itemId == itemId);
    return found.isEmpty ? 0 : found.first.quantity;
  }

  void add(MenuItem item) {
    final idx = _items.indexWhere((i) => i.item.itemId == item.itemId);
    if (idx >= 0) {
      _items[idx].quantity++;
    } else {
      _items.add(CartItem(item: item));
    }
    notifyListeners();
    saveCart();
  }

  void remove(MenuItem item) {
    final idx = _items.indexWhere((i) => i.item.itemId == item.itemId);
    if (idx < 0) return;
    if (_items[idx].quantity > 1) {
      _items[idx].quantity--;
    } else {
      _items.removeAt(idx);
    }
    notifyListeners();
    saveCart();
  }

  void clear() {
    _items.clear();
    saveCart();
    notifyListeners();
  }

  void setOrderType(String t)       { _orderType = t; notifyListeners(); saveCart(); }
  void setTableNumber(String? t)    { _tableNumber = t; notifyListeners(); saveCart(); }
  void setDeliveryAddress(String? a){ _deliveryAddress = a; notifyListeners(); saveCart(); }
  void setNotes(String? n)          { _notes = n; notifyListeners(); saveCart(); }

  List<Map<String, dynamic>> toOrderItems() =>
      _items.map((i) => i.toOrderJson()).toList();
}
