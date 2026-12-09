import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../theme.dart';
import 'nav_shell.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  static const _items = [
    (title: 'Bot Profile', subtitle: 'Identity and public information', route: '/profile', icon: Icons.smart_toy_outlined),
    (title: 'Messages', subtitle: 'Compose and manage bot messages', route: '/messages', icon: Icons.message_outlined),
    (title: 'Chats & Groups', subtitle: 'Conversations and members', route: '/chats', icon: Icons.groups_outlined),
    (title: 'Automation', subtitle: 'Rules and scheduled tasks', route: '/automation', icon: Icons.account_tree_outlined),
    (title: 'Notifications', subtitle: 'Alerts and notification preferences', route: '/notifications', icon: Icons.notifications_outlined),
    (title: 'Settings', subtitle: 'Runtime and application settings', route: '/settings', icon: Icons.settings_outlined),
    (title: 'Diagnostics', subtitle: 'Connection health and logs', route: '/diagnostics', icon: Icons.monitor_heart_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return NavShell(
      currentIndex: 3,
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: Text('Manage your bot', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
          ),
          for (final item in _items)
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.accent.withValues(alpha: 0.10),
                  child: Icon(item.icon, color: AppColors.accent),
                ),
                title: Text(item.title),
                subtitle: Text(item.subtitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.go(item.route),
              ),
            ),
        ],
      ),
    );
  }
}
