import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../theme.dart';

class NavShell extends StatelessWidget {
  final Widget body;
  final int currentIndex;
  final Widget? floatingActionButton;
  final String? title;

  const NavShell({
    super.key,
    required this.body,
    required this.currentIndex,
    this.floatingActionButton,
    this.title,
  });

  static const _destinations = [
    ('Dashboard', '/dashboard'),
    ('Commands', '/commands'),
    ('Activity', '/activity'),
    ('More', '/more'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title ?? _destinations[currentIndex].$1),
        actions: [
          IconButton(
            tooltip: 'Bot profile',
            onPressed: () => context.go('/profile'),
            icon: const Icon(Icons.smart_toy_outlined),
          ),
        ],
      ),
      drawer: NavigationDrawer(
        onDestinationSelected: (index) {
          Navigator.pop(context);
          const routes = [
            '/dashboard', '/commands', '/activity', '/profile',
            '/messages', '/chats', '/automation', '/notifications',
            '/settings', '/diagnostics',
          ];
          context.go(routes[index]);
        },
        children: const [
          Padding(
            padding: EdgeInsets.fromLTRB(28, 20, 16, 12),
            child: Text('TELE BOT GRAM', style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.1)),
          ),
          NavigationDrawerDestination(icon: Icon(Icons.dashboard_outlined), label: Text('Dashboard')),
          NavigationDrawerDestination(icon: Icon(Icons.terminal), label: Text('Commands')),
          NavigationDrawerDestination(icon: Icon(Icons.bolt_outlined), label: Text('Activity')),
          Divider(),
          NavigationDrawerDestination(icon: Icon(Icons.smart_toy_outlined), label: Text('Bot Profile')),
          NavigationDrawerDestination(icon: Icon(Icons.message_outlined), label: Text('Messages')),
          NavigationDrawerDestination(icon: Icon(Icons.groups_outlined), label: Text('Chats & Groups')),
          NavigationDrawerDestination(icon: Icon(Icons.account_tree_outlined), label: Text('Automation')),
          NavigationDrawerDestination(icon: Icon(Icons.notifications_outlined), label: Text('Notifications')),
          Divider(),
          NavigationDrawerDestination(icon: Icon(Icons.settings_outlined), label: Text('Settings')),
          NavigationDrawerDestination(icon: Icon(Icons.monitor_heart_outlined), label: Text('Diagnostics')),
        ],
      ),
      body: body,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        indicatorColor: AppColors.accent.withValues(alpha: 0.15),
        onDestinationSelected: (index) => context.go(_destinations[index].$2),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.terminal), label: 'Commands'),
          NavigationDestination(icon: Icon(Icons.bolt_outlined), selectedIcon: Icon(Icons.bolt), label: 'Activity'),
          NavigationDestination(icon: Icon(Icons.grid_view_outlined), selectedIcon: Icon(Icons.grid_view), label: 'More'),
        ],
      ),
    );
  }
}
