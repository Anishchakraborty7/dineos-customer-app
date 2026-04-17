import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  String? _token;
  String? _apiKey;

  // Initialize by loading stored API key and token
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _apiKey = prefs.getString(AppConfig.apiKeyStorageKey);
    _token = prefs.getString('customer_token');
  }

  /// Set the API key dynamically (e.g., when user enters it)
  Future<void> setApiKey(String apiKey) async {
    _apiKey = apiKey;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConfig.apiKeyStorageKey, apiKey);
  }

  /// Get the current API key
  String? getApiKey() => _apiKey;

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (_apiKey != null) 'X-API-Key': _apiKey!,
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  Future<void> loadToken() async {
    await initialize();
  }

  Future<void> saveToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('customer_token', token);
  }

  Future<void> clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('customer_token');
    await prefs.remove('customer_data');
  }

  bool get isLoggedIn => _token != null;

  Future<Map<String, dynamic>> _get(String path) async {
    if (_apiKey == null) throw ApiException('API Key not configured', 401);
    final res = await http
        .get(Uri.parse('${AppConfig.baseUrl}$path'), headers: _headers)
        .timeout(AppConfig.timeout);
    return _handle(res);
  }

  Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body) async {
    if (_apiKey == null) throw ApiException('API Key not configured', 401);
    final res = await http
        .post(Uri.parse('${AppConfig.baseUrl}$path'),
            headers: _headers, body: jsonEncode(body))
        .timeout(AppConfig.timeout);
    return _handle(res);
  }

  Future<Map<String, dynamic>> _patch(String path, Map<String, dynamic> body) async {
    if (_apiKey == null) throw ApiException('API Key not configured', 401);
    final res = await http
        .patch(Uri.parse('${AppConfig.baseUrl}$path'),
            headers: _headers, body: jsonEncode(body))
        .timeout(AppConfig.timeout);
    return _handle(res);
  }

  Map<String, dynamic> _handle(http.Response res) {
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode >= 200 && res.statusCode < 300) return data;
    throw ApiException(data['error'] ?? 'An error occurred', res.statusCode);
  }

  // ── Restaurant ────────────────────────────────────────────────
  Future<Map<String, dynamic>> getConfig() => _get('/v1/config');

  // ── Menu ──────────────────────────────────────────────────────
  Future<Map<String, dynamic>> getMenu() => _get('/v1/menu');
  Future<List<dynamic>> getFeatured() async {
    final r = await _get('/v1/menu/featured');
    return r['data']['items'] as List;
  }
  Future<List<dynamic>> searchMenu(String q) async {
    final r = await _get('/v1/menu/search?q=${Uri.encodeComponent(q)}');
    return r['data']['items'] as List;
  }

  // ── Auth ──────────────────────────────────────────────────────
  Future<Map<String, dynamic>> signup(String phone, String password, {String? name, String? email}) async {
    final r = await _post('/v1/auth/signup', {
      'phone': phone, 'password': password,
      if (name != null) 'name': name,
      if (email != null) 'email': email,
    });
    await saveToken(r['data']['token']);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('customer_data', jsonEncode(r['data']['customer']));
    return r['data'];
  }

  Future<Map<String, dynamic>> login(String phone, String password) async {
    final r = await _post('/v1/auth/login', {'phone': phone, 'password': password});
    await saveToken(r['data']['token']);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('customer_data', jsonEncode(r['data']['customer']));
    return r['data'];
  }

  Future<Map<String, dynamic>> getProfile() async {
    final r = await _get('/v1/auth/me');
    return r['data'];
  }

  Future<void> updateProfile({String? name, String? email, String? address}) async {
    await _patch('/v1/auth/me', {
      if (name != null) 'name': name,
      if (email != null) 'email': email,
      if (address != null) 'address': address,
    });
  }

  // ── Orders ────────────────────────────────────────────────────
  Future<Map<String, dynamic>> placeOrder({
    required List<Map<String, dynamic>> items,
    required String orderType,
    String? tableNumber,
    String? deliveryAddress,
    String? notes,
  }) async {
    final r = await _post('/v1/orders', {
      'items': items,
      'order_type': orderType,
      if (tableNumber != null) 'table_number': tableNumber,
      if (deliveryAddress != null) 'delivery_address': deliveryAddress,
      if (notes != null) 'customer_notes': notes,
    });
    return r['data'];
  }

  Future<List<dynamic>> getMyOrders() async {
    final r = await _get('/v1/orders/my');
    return r['data']['orders'] as List;
  }

  Future<Map<String, dynamic>> trackOrder(String orderId) async {
    final r = await _get('/v1/orders/$orderId/track');
    return r['data'];
  }

  // ── Reservations ──────────────────────────────────────────────
  Future<Map<String, dynamic>> makeReservation({
    required String guestName,
    required String guestPhone,
    required int partySize,
    required String date,
    required String time,
    String? occasion,
    String? requests,
  }) async {
    final r = await _post('/v1/reservations', {
      'guest_name': guestName,
      'guest_phone': guestPhone,
      'party_size': partySize,
      'reservation_date': date,
      'reservation_time': time,
      if (occasion != null) 'occasion': occasion,
      if (requests != null) 'special_requests': requests,
    });
    return r['data'];
  }

  Future<Map<String, dynamic>> checkAvailability(String date, int partySize) async {
    final r = await _get('/v1/reservations/availability?date=$date&party_size=$partySize');
    return r['data'];
  }

  // ── Events ────────────────────────────────────────────────────
  Future<List<dynamic>> getEvents() async {
    final r = await _get('/v1/events');
    return r['data']['events'] as List;
  }

  Future<Map<String, dynamic>> registerForEvent(String eventId, {String? performanceType}) async {
    final r = await _post('/v1/events/$eventId/register', {
      if (performanceType != null) 'performance_type': performanceType,
      'role': performanceType != null ? 'performer' : 'attendee'
    });
    return r['data'];
  }
}

class ApiException implements Exception {
  final String message;
  final int statusCode;
  ApiException(this.message, this.statusCode);
  @override
  String toString() => message;
}
