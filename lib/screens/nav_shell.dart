import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme.dart';

class NavShell extends StatelessWidget {
  final Widget body;
  final int currentIndex;
  final Widget? floatingActionButton;

  const NavShell({
    super.key,
    required this.body,
    required this.currentIndex,
    this.floatingActionButton,
  });

  @override
  Widget build(BuildContext context) {
    const titles = ['Dashboard', 'Commands', 'Activity', 'Settings'];
    return Scaffold(
      appBar: AppBar(title: Text(titles[currentIndex])),
      body: body,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        indicatorColor: AppColors.accent.withOpacity(0.15),
        onDestinationSelected: (index) {
          context.go([
            '/dashboard',
            '/commands',
            '/activity',
            '/settings',
          ][index]);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.terminal),
            label: 'Commands',
          ),
          NavigationDestination(
            icon: Icon(Icons.bolt_outlined),
            selectedIcon: Icon(Icons.bolt),
            label: 'Activity',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
