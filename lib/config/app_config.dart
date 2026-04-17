// ============================================================
// DineOS Customer App — Restaurant Configuration
// ============================================================
// API Key is now dynamically configurable via SharedPreferences
// ============================================================

class AppConfig {
  /// Your production backend URL
  static const String baseUrl = 'https://dineos-api.onrender.com';

  /// App display name (can be updated from server config)
  static const String appName = 'DineOS';

  // ── DO NOT CHANGE BELOW THIS LINE ────────────────────────
  static const Duration timeout = Duration(seconds: 15);
  static const String version = '1.0.0';
  static const String apiKeyStorageKey = 'dineos_api_key';
}
