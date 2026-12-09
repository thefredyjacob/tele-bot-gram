import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';

import '../providers/bot_providers.dart';
import '../services/foreground_service.dart';
import '../theme.dart';
import 'nav_shell.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _running = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _loadServiceState();
  }

  Future<void> _loadServiceState() async {
    final running = await BotBackgroundService.isRunning;
    if (mounted) setState(() => _running = running);
  }

  Future<void> _toggleService(bool enabled) async {
    setState(() => _busy = true);
    try {
      if (enabled) {
        await BotBackgroundService.start();
      } else {
        await BotBackgroundService.stop();
      }
      if (mounted) setState(() => _running = enabled);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Foreground service error: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _logout() async {
    setState(() => _busy = true);
    try {
      await BotBackgroundService.stop();
      await ref.read(tdlibServiceProvider).logout();
      await const FlutterSecureStorage().deleteAll();
      if (mounted) context.go('/auth');
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not disconnect cleanly: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return NavShell(
      currentIndex: 3,
      title: 'Settings',
      body: ListView(
        children: [
          Card(
            child: SwitchListTile(
              title: const Text('Keep bot reachable'),
              subtitle: const Text(
                'Run an Android foreground service while TDLib is connected.',
              ),
              value: _running,
              onChanged: _busy ? null : _toggleService,
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 12, 20, 4),
            child: Text(
              'Account',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.logout, color: AppColors.danger),
              title: const Text(
                'Disconnect bot',
                style: TextStyle(color: AppColors.danger),
              ),
              onTap: _busy ? null : _logout,
            ),
          ),
        ],
      ),
    );
  }
}
