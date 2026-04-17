import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  final _phoneCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _nameCtrl     = TextEditingController();
  final _emailCtrl    = TextEditingController();
  bool _obscure = true;
  String? _err;

  @override
  void initState() { super.initState(); _tab = TabController(length: 2, vsync: this); }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final cs   = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Account'),
        bottom: TabBar(
          controller: _tab,
          indicatorColor: cs.primary,
          tabs: const [Tab(text: 'Login'), Tab(text: 'Sign Up')],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: [_loginForm(auth, cs), _signupForm(auth, cs)],
      ),
    );
  }

  Widget _loginForm(AuthProvider auth, ColorScheme cs) => SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: Column(children: [
      const SizedBox(height: 20),
      Icon(Icons.lock_open_outlined, size: 64, color: cs.primary),
      const SizedBox(height: 24),
      TextField(controller: _phoneCtrl,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
              labelText: 'Phone Number', prefixIcon: Icon(Icons.phone_outlined)),
          style: const TextStyle(color: Colors.white)),
      const SizedBox(height: 16),
      TextField(controller: _passwordCtrl,
          obscureText: _obscure,
          decoration: InputDecoration(
            labelText: 'Password',
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
                icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
                onPressed: () => setState(() => _obscure = !_obscure)),
          ),
          style: const TextStyle(color: Colors.white)),
      if (_err != null) ...[
        const SizedBox(height: 12),
        Container(padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.withValues(alpha: 0.3))),
            child: Text(_err!, style: const TextStyle(color: Colors.red, fontSize: 13))),
      ],
      const SizedBox(height: 24),
      ElevatedButton(
        onPressed: auth.loading ? null : () => _login(auth),
        child: auth.loading
            ? const SizedBox(width: 20, height: 20,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
            : const Text('Login'),
      ),
    ]),
  );

  Widget _signupForm(AuthProvider auth, ColorScheme cs) => SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: Column(children: [
      const SizedBox(height: 20),
      Icon(Icons.person_add_outlined, size: 64, color: cs.primary),
      const SizedBox(height: 24),
      TextField(controller: _nameCtrl,
          decoration: const InputDecoration(labelText: 'Full Name',
              prefixIcon: Icon(Icons.person_outline)),
          style: const TextStyle(color: Colors.white)),
      const SizedBox(height: 16),
      TextField(controller: _phoneCtrl,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(labelText: 'Phone Number *',
              prefixIcon: Icon(Icons.phone_outlined)),
          style: const TextStyle(color: Colors.white)),
      const SizedBox(height: 16),
      TextField(controller: _emailCtrl,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Email (optional)',
              prefixIcon: Icon(Icons.email_outlined)),
          style: const TextStyle(color: Colors.white)),
      const SizedBox(height: 16),
      TextField(controller: _passwordCtrl,
          obscureText: _obscure,
          decoration: InputDecoration(
            labelText: 'Password *',
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
                icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
                onPressed: () => setState(() => _obscure = !_obscure)),
          ),
          style: const TextStyle(color: Colors.white)),
      if (_err != null) ...[
        const SizedBox(height: 12),
        Container(padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.withValues(alpha: 0.3))),
            child: Text(_err!, style: const TextStyle(color: Colors.red, fontSize: 13))),
      ],
      const SizedBox(height: 24),
      ElevatedButton(
        onPressed: auth.loading ? null : () => _signup(auth),
        child: auth.loading
            ? const SizedBox(width: 20, height: 20,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
            : const Text('Create Account'),
      ),
    ]),
  );

  Future<void> _login(AuthProvider auth) async {
    setState(() => _err = null);
    try {
      await auth.login(_phoneCtrl.text.trim(), _passwordCtrl.text);
      if (!mounted) return;
      Navigator.pop(context);
    } on ApiException catch (e) {
      setState(() => _err = e.message);
    } catch (e) {
      setState(() => _err = 'Login failed. Check your connection.');
    }
  }

  Future<void> _signup(AuthProvider auth) async {
    if (_phoneCtrl.text.trim().isEmpty || _passwordCtrl.text.isEmpty) {
      setState(() => _err = 'Phone and password are required'); return;
    }
    setState(() => _err = null);
    try {
      await auth.signup(_phoneCtrl.text.trim(), _passwordCtrl.text,
          name: _nameCtrl.text.trim().isEmpty ? null : _nameCtrl.text.trim(),
          email: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim());
      if (!mounted) return;
      Navigator.pop(context);
    } on ApiException catch (e) {
      setState(() => _err = e.message);
    } catch (e) {
      setState(() => _err = 'Signup failed. Check your connection.');
    }
  }

  @override
  void dispose() {
    _tab.dispose(); _phoneCtrl.dispose(); _passwordCtrl.dispose();
    _nameCtrl.dispose(); _emailCtrl.dispose(); super.dispose();
  }
}
