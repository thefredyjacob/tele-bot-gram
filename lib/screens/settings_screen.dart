import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';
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

  Future<void> _logout() async {
    await BotBackgroundService.stop();
    await const FlutterSecureStorage().deleteAll();
    if (mounted) context.go('/auth');
  }

  @override
  Widget build(BuildContext context) {
    return NavShell(
      currentIndex: 3,
      body: ListView(
        children: [
          Card(
            child: SwitchListTile(
              title: const Text('Keep bot reachable'),
              subtitle: const Text('Foreground service keeps TDLib alive'),
              value: _running,
              onChanged: (v) async {
                if (v) { await BotBackgroundService.start(); } else { await BotBackgroundService.stop(); }
                setState(() => _running = v);
              },
            ),
          ),
          Card(child: ListTile(leading: const Icon(Icons.logout, color: AppColors.danger), title: const Text('Disconnect', style: TextStyle(color: AppColors.danger)), onTap: _logout)),
        ],
      ),
    );
  }
}
