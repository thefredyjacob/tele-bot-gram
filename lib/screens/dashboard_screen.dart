import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tdlib/tdlib.dart' as td;

import '../providers/bot_providers.dart';
import '../theme.dart';
import 'nav_shell.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(botInfoProvider);
    return NavShell(
      currentIndex: 0,
      body: info.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (bot) {
          if (bot == null) {
            return const Center(child: Text('Connect a bot to continue.'));
          }
          final usernames = bot.usernames?.activeUsernames ?? const <String>[];
          final username = usernames.isEmpty ? 'No username set' : '@' + usernames.first;
          final canEdit = bot.type is td.UserTypeBot &&
              (bot.type as td.UserTypeBot).canBeEdited;

          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 12),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        username,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        (bot.firstName + ' ' + bot.lastName).trim(),
                        style: const TextStyle(color: AppColors.meta),
                      ),
                      const SizedBox(height: 16),
                      Text('Bot ID: ' + bot.id.toString()),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.circle,
                            size: 10,
                            color: canEdit ? AppColors.success : AppColors.meta,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            canEdit
                                ? 'Profile editing available'
                                : 'Limited profile permissions',
                            style: const TextStyle(color: AppColors.meta),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 12, 20, 4),
                child: Text(
                  'Connection',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
              const Card(
                child: ListTile(
                  leading: Icon(Icons.shield_outlined, color: AppColors.success),
                  title: Text('TDLib session connected'),
                  subtitle: Text('The bot is authenticated on this device.'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
