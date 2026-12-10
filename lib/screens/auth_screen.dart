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
  final _valueCtrl = TextEditingController();
  static const _storage = FlutterSecureStorage();

  StreamSubscription<bool>? _authSubscription;
  bool _loading = false;
  bool _started = false;
  String? _error;
  String _status = 'Sign in with your Telegram account.';
  String _step = 'credentials';

  @override
  void initState() {
    super.initState();
    _authSubscription = ref.read(tdlibServiceProvider).authState.listen(
      (authenticated) {
        if (!mounted) {
          return;
        }
        if (authenticated) {
          setState(() {
            _loading = false;
            _error = null;
            _status = 'Telegram account connected.';
          });
          context.go('/dashboard');
        }
      },
      onError: (Object error) {
        if (mounted) {
          setState(() {
            _loading = false;
            _error = error.toString();
          });
        }
      },
    );
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    try {
      final values = await Future.wait<String?>([
        _storage.read(key: 'api_id'),
        _storage.read(key: 'api_hash'),
      ]);
      if (!mounted) {
        return;
      }
      _apiIdCtrl.text = values[0] ?? '';
      _apiHashCtrl.text = values[1] ?? '';
      final service = ref.read(tdlibServiceProvider);
      if (service.isAuthenticated) {
        context.go('/dashboard');
        return;
      }
      if (service.isInitializing) {
        _started = true;
        _loading = false;
        _step = service.authorizationStep;
        _status = service.authorizationStatus;
      }
      if (service.lastError != null) _error = service.lastError;
      setState(() {});
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    }
  }

  Future<void> _startLogin() async {
    final apiId = _apiIdCtrl.text.trim();
    final apiHash = _apiHashCtrl.text.trim();
    if (int.tryParse(apiId) == null || int.parse(apiId) <= 0 || apiHash.isEmpty) {
      setState(() => _error = 'Enter a valid API ID and API Hash from my.telegram.org.');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      await _storage.write(key: 'api_id', value: apiId);
      await _storage.write(key: 'api_hash', value: apiHash);
      final service = ref.read(tdlibServiceProvider);
      await service.initialize(apiId, apiHash);
      if (!mounted) return;
      setState(() {
        _started = true;
        _loading = false;
        _step = service.authorizationStep;
        _status = service.authorizationStatus;
      });
    } catch (error) {
      if (mounted) setState(() { _loading = false; _error = error.toString(); });
    }
  }

  Future<void> _submit() async {
    final service = ref.read(tdlibServiceProvider);
    setState(() { _loading = true; _error = null; });
    try {
      switch (_step) {
        case 'phone':
          await service.submitPhoneNumber(_valueCtrl.text);
        case 'code':
          await service.submitCode(_valueCtrl.text);
        case 'password':
          await service.submitPassword(_valueCtrl.text);
        case 'email':
          await service.submitEmail(_valueCtrl.text);
        case 'emailCode':
          await service.submitEmailCode(_valueCtrl.text);
        default:
          throw StateError('Unsupported Telegram authorization step: $_step');
      }
      if (mounted) {
        setState(() {
          _loading = false;
          _valueCtrl.clear();
          _step = service.authorizationStep;
          _status = service.authorizationStatus;
        });
      }
    } catch (error) {
      if (mounted) setState(() { _loading = false; _error = error.toString(); });
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _apiIdCtrl.dispose();
    _apiHashCtrl.dispose();
    _valueCtrl.dispose();
    super.dispose();
  }

  String get _prompt => switch (_step) {
    'initializing' => 'Preparing secure Telegram connection…',
    'phone' => 'Phone number (international format)',
    'code' => 'Telegram login code',
    'password' => 'Two-step verification password',
    'email' => 'Email address',
    'emailCode' => 'Email verification code',
    _ => 'Authorization input',
  };

  @override
  Widget build(BuildContext context) {
    final service = ref.watch(tdlibServiceProvider);
    if (_started && _step != service.authorizationStep) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _step = service.authorizationStep;
            _status = service.authorizationStatus;
          });
        }
      });
    }
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 40),
            const Text('Tele Bot Gram', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w600)),
            const Text('Telegram Account Login', style: TextStyle(fontSize: 16, color: AppColors.meta)),
            const SizedBox(height: 12),
            Text(_status, style: const TextStyle(color: AppColors.meta)),
            if (!_started) ...[
              const SizedBox(height: 28),
              TextField(controller: _apiIdCtrl, enabled: !_loading, decoration: const InputDecoration(labelText: 'API ID'), keyboardType: TextInputType.number),
              const SizedBox(height: 12),
              TextField(controller: _apiHashCtrl, enabled: !_loading, decoration: const InputDecoration(labelText: 'API Hash'), autocorrect: false),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _loading ? null : _startLogin,
                style: FilledButton.styleFrom(backgroundColor: AppColors.accent, minimumSize: const Size.fromHeight(52)),
                child: _loading ? const CircularProgressIndicator() : const Text('Continue'),
              ),
            ] else if (_step == 'initializing') ...[
              const SizedBox(height: 28),
              const Center(child: CircularProgressIndicator()),
            ] else ...[
              const SizedBox(height: 28),
              TextField(
                controller: _valueCtrl,
                enabled: !_loading,
                obscureText: _step == 'password',
                keyboardType: _step == 'phone' ? TextInputType.phone : TextInputType.text,
                decoration: InputDecoration(labelText: _prompt),
                autocorrect: false,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _loading ? null : _submit,
                style: FilledButton.styleFrom(backgroundColor: AppColors.accent, minimumSize: const Size.fromHeight(52)),
                child: _loading ? const CircularProgressIndicator() : const Text('Submit'),
              ),
            ],
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(_error!, style: const TextStyle(color: AppColors.danger)),
              ),
            const SizedBox(height: 16),
            const Text(
              'Your Telegram session is stored in the app’s private TDLib database. Never share your login code or two-step verification password.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.meta),
            ),
          ],
        ),
      ),
    );
  }
}
