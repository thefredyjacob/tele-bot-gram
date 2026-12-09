import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';
import '../providers/bot_providers.dart';
import '../theme.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});
  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _apiIdCtrl = TextEditingController();
  final _apiHashCtrl = TextEditingController();
  final _tokenCtrl = TextEditingController();
  final _storage = const FlutterSecureStorage();
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    _apiIdCtrl.text = await _storage.read(key: 'api_id') ?? '';
    _apiHashCtrl.text = await _storage.read(key: 'api_hash') ?? '';
    _tokenCtrl.text = await _storage.read(key: 'bot_token') ?? '';
  }

  Future<void> _login() async {
    if (_apiIdCtrl.text.isEmpty || _apiHashCtrl.text.isEmpty || _tokenCtrl.text.isEmpty) {
      setState(() => _error = 'All fields are required');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      await _storage.write(key: 'api_id', value: _apiIdCtrl.text.trim());
      await _storage.write(key: 'api_hash', value: _apiHashCtrl.text.trim());
      await _storage.write(key: 'bot_token', value: _tokenCtrl.text.trim());

      final svc = ref.read(tdlibServiceProvider);
      await svc.initialize(_apiIdCtrl.text.trim(), _apiHashCtrl.text.trim(), _tokenCtrl.text.trim());
      
      svc.authState.listen((authed) {
        if (authed && mounted) context.go('/dashboard');
      });
    } catch (e) {
      setState(() { _error = 'Auth failed: $e'; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 40),
            const Text('Tele Bot Gram', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w600)),
            const Text('TDLib Bot Manager', style: TextStyle(fontSize: 16, color: AppColors.meta)),
            const SizedBox(height: 40),
            TextField(controller: _apiIdCtrl, decoration: const InputDecoration(hintText: 'API ID (from my.telegram.org)'), keyboardType: TextInputType.number),
            const SizedBox(height: 12),
            TextField(controller: _apiHashCtrl, decoration: const InputDecoration(hintText: 'API Hash')),
            const SizedBox(height: 12),
            TextField(controller: _tokenCtrl, decoration: const InputDecoration(hintText: 'Bot Token'), obscureText: true),
            if (_error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(_error!, style: const TextStyle(color: AppColors.danger))),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _loading ? null : _login,
              style: FilledButton.styleFrom(backgroundColor: AppColors.accent, minimumSize: const Size.fromHeight(52)),
              child: _loading ? const CircularProgressIndicator(color: Colors.white) : const Text('Connect via TDLib'),
            ),
          ],
        ),
      ),
    );
  }
}
