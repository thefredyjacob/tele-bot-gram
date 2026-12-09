import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tdlib/td_api.dart' as td_api;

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
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(botInfoProvider);
          ref.invalidate(botCommandsProvider);
          await ref.read(botInfoProvider.future);
        },
        child: info.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => ListView(
            children: [
              const SizedBox(height: 100),
              const Icon(Icons.error_outline, size: 48, color: AppColors.danger),
              const SizedBox(height: 12),
              Center(child: Text('Could not load bot information: $error')),
              Center(
                child: TextButton(
                  onPressed: () => ref.invalidate(botInfoProvider),
                  child: const Text('Try again'),
                ),
              ),
            ],
          ),
          data: (bot) {
            if (bot == null) {
              return ListView(
                children: const [
                  SizedBox(height: 100),
                  Center(child: Text('Connect a bot to continue.')),
                ],
              );
            }
            final usernames = bot.usernames?.activeUsernames ?? const <String>[];
            final username = usernames.isEmpty ? 'No username set' : '@${usernames.first}';
            final canEdit = bot.type is td_api.UserTypeBot &&
                (bot.type as td_api.UserTypeBot).canBeEdited;
            final service = ref.read(tdlibServiceProvider);

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundColor: AppColors.accent.withValues(alpha: 0.12),
                              child: const Icon(Icons.smart_toy, color: AppColors.accent, size: 30),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    username,
                                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                                  ),
                                  Text(
                                    '${bot.firstName} ${bot.lastName}'.trim(),
                                    style: const TextStyle(color: AppColors.meta),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Manage bot profile',
                              onPressed: () => context.go('/profile'),
                              icon: const Icon(Icons.edit_outlined),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Text('Bot ID: ${bot.id}'),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.circle, size: 10, color: canEdit ? AppColors.success : AppColors.meta),
                            const SizedBox(width: 8),
                            Text(
                              canEdit ? 'Profile editing available' : 'Limited profile permissions',
                              style: const TextStyle(color: AppColors.meta),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: () => context.go('/profile'),
                          icon: const Icon(Icons.manage_accounts_outlined),
                          label: const Text('Manage bot profile'),
                        ),
                      ],
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(4, 12, 4, 4),
                  child: Text('Connection', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.cloud_done_outlined, color: AppColors.success),
                    title: const Text('TDLib session connected'),
                    subtitle: Text(service.authorizationStatus),
                    trailing: const Icon(Icons.check_circle, color: AppColors.success),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(4, 12, 4, 4),
                  child: Text('Quick access', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                ),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.terminal),
                        title: const Text('Bot commands'),
                        subtitle: const Text('Create and manage Telegram commands'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.go('/commands'),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      ListTile(
                        leading: const Icon(Icons.bolt_outlined),
                        title: const Text('Activity monitor'),
                        subtitle: const Text('View live TDLib updates'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.go('/activity'),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      ListTile(
                        leading: const Icon(Icons.grid_view_outlined),
                        title: const Text('All modules'),
                        subtitle: const Text('Messages, chats, automation and settings'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.go('/more'),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
