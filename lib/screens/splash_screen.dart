import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../config/app_config.dart';
import '../services/api_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  final _apiKeyController = TextEditingController();
  bool _showApiKeyEntry = false;
  bool _loading = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);
    _ctrl.forward();
    _loadApp();
  }

  Future<void> _loadApp() async {
    final api = ApiService();
    await api.initialize();

    if (api.getApiKey() == null || api.getApiKey()!.isEmpty) {
      // Show API key entry screen
      if (!mounted) return;
      setState(() => _showApiKeyEntry = true);
      return;
    }

    // Proceed with loading app
    await _proceedWithAppLoad();
  }

  Future<void> _proceedWithAppLoad() async {
    if (!mounted) return;
    setState(() => _loading = true);
    try {
      final app = context.read<AppProvider>();
      final auth = context.read<AuthProvider>();
      final cart = context.read<CartProvider>();

      await Future.wait([app.loadApp(), auth.init()]);
      await cart.loadCart(app.allItems);

      if (!mounted) return;
      await Future.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/home');
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Failed to load app: ${e.toString()}';
        _loading = false;
      });
    }
  }

  Future<void> _setApiKey() async {
    final key = _apiKeyController.text.trim();
    if (key.isEmpty) {
      setState(() => _errorMessage = 'Please enter an API key');
      return;
    }
    if (!key.startsWith('rk_live_')) {
      setState(() => _errorMessage = 'Invalid API key format');
      return;
    }

    try {
      final api = ApiService();
      await api.setApiKey(key);
      setState(() {
        _errorMessage = '';
        _showApiKeyEntry = false;
      });
      await _proceedWithAppLoad();
    } catch (e) {
      setState(() => _errorMessage = 'Failed to set API key: ${e.toString()}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    if (_showApiKeyEntry) {
      return Scaffold(
        backgroundColor: const Color(0xFF0F0F1A),
        body: Center(
          child: FadeTransition(
            opacity: _fade,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    margin: const EdgeInsets.only(bottom: 24),
                    decoration: BoxDecoration(
                      color: primary.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                      border: Border.all(color: primary, width: 2),
                    ),
                    child: Icon(Icons.restaurant_menu, size: 48, color: primary),
                  ),
                  Text(
                    AppConfig.appName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Configure Your Restaurant',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  const SizedBox(height: 40),
                  TextField(
                    controller: _apiKeyController,
                    enabled: !_loading,
                    decoration: InputDecoration(
                      labelText: 'API Key',
                      hintText: 'rk_live_xxxxxxxxxxxxxxxx',
                      prefixIcon: const Icon(Icons.vpn_key),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      errorText: _errorMessage.isEmpty ? null : _errorMessage,
                    ),
                    obscureText: true,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Enter your restaurant API key from DineOS Super Admin',
                    style: TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _loading ? null : _setApiKey,
                    icon: _loading
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(primary),
                            ),
                          )
                        : const Icon(Icons.check),
                    label: Text(_loading ? 'Loading...' : 'Continue'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      body: FadeTransition(
        opacity: _fade,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: primary, width: 2),
                ),
                child: Icon(Icons.restaurant_menu, size: 48, color: primary),
              ),
              const SizedBox(height: 24),
              const Text(AppConfig.appName,
                  style: TextStyle(
                      color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
              const SizedBox(height: 40),
              SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(primary), strokeWidth: 2)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _apiKeyController.dispose();
    super.dispose();
  }
}
