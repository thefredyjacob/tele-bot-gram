import 'dart:async';

import 'package:material_ui/material_ui.dart';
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
  static const _storage = FlutterSecureStorage();

  StreamSubscription<bool>? _authSubscription;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _authSubscription = ref.read(tdlibServiceProvider).authState.listen(
      (authenticated) {
        if (!mounted) return;
        if (authenticated) {
          setState(() {
            _loading = false;
            _error = null;
          });
          context.go('/dashboard');
        }
      },
      onError: (Object error) {
        if (!mounted) return;
        setState(() {
          _loading = false;
          _error = error.toString();
        });
      },
    );
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    try {
      final values = await Future.wait<String?>([
        _storage.read(key: 'api_id'),
        _storage.read(key: 'api_hash'),
        _storage.read(key: 'bot_token'),
      ]);
      if (!mounted) return;
      _apiIdCtrl.text = values[0] ?? '';
      _apiHashCtrl.text = values[1] ?? '';
      _tokenCtrl.text = values[2] ?? '';
      final startupError = ref.read(tdlibServiceProvider).lastError;
      if (startupError != null) _error = startupError;
      setState(() {});
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    }
  }

  Future<void> _login() async {
    final apiId = _apiIdCtrl.text.trim();
    final apiHash = _apiHashCtrl.text.trim();
    final token = _tokenCtrl.text.trim();
    if (apiId.isEmpty || apiHash.isEmpty || token.isEmpty) {
      setState(() => _error = 'All fields are required.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await _storage.write(key: 'api_id', value: apiId);
      await _storage.write(key: 'api_hash', value: apiHash);
      await _storage.write(key: 'bot_token', value: token);
      await ref.read(tdlibServiceProvider).initialize(apiId, apiHash, token);
    } catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = error.toString();
        });
      }
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _apiIdCtrl.dispose();
    _apiHashCtrl.dispose();
    _tokenCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 40),
            const Text(
              'Tele Bot Gram',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.w600),
            ),
            const Text(
              'TDLib Bot Manager',
              style: TextStyle(fontSize: 16, color: AppColors.meta),
            ),
            const SizedBox(height: 40),
            TextField(
              controller: _apiIdCtrl,
              decoration: const InputDecoration(
                labelText: 'API ID',
                hintText: 'From my.telegram.org',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _apiHashCtrl,
              decoration: const InputDecoration(labelText: 'API Hash'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _tokenCtrl,
              decoration: const InputDecoration(labelText: 'Bot Token'),
              obscureText: true,
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  _error!,
                  style: const TextStyle(color: AppColors.danger),
                ),
              ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _loading ? null : _login,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.accent,
                minimumSize: const Size.fromHeight(52),
              ),
              child: _loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Connect via TDLib'),
            ),
          ],
        ),
      ),
    );
  }
}
