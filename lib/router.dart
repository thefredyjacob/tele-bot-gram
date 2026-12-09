import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'providers/bot_providers.dart';
import 'screens/activity_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/bot_profile_screen.dart';
import 'screens/commands_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/feature_screen.dart';
import 'screens/more_screen.dart';
import 'screens/settings_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final service = ref.watch(tdlibServiceProvider);
  final router = GoRouter(
    initialLocation: '/auth',
    refreshListenable: service,
    redirect: (context, state) {
      final authenticated = service.isAuthenticated;
      final atAuth = state.matchedLocation == '/auth';
      if (!authenticated && !atAuth) return '/auth';
      if (authenticated && atAuth) return '/dashboard';
      return null;
    },
    routes: [
      GoRoute(path: '/auth', builder: (_, _) => const AuthScreen()),
      GoRoute(path: '/dashboard', builder: (_, _) => const DashboardScreen()),
      GoRoute(path: '/commands', builder: (_, _) => const CommandsScreen()),
      GoRoute(path: '/activity', builder: (_, _) => const ActivityScreen()),
      GoRoute(path: '/more', builder: (_, _) => const MoreScreen()),
      GoRoute(path: '/profile', builder: (_, _) => const BotProfileScreen()),
      GoRoute(path: '/messages', builder: (_, _) => const FeatureScreen(title: 'Messages', description: 'Compose, send, edit and manage messages sent by your bot.', icon: Icons.message_outlined)),
      GoRoute(path: '/chats', builder: (_, _) => const FeatureScreen(title: 'Chats & Groups', description: 'Browse conversations and manage group interactions.', icon: Icons.groups_outlined)),
      GoRoute(path: '/automation', builder: (_, _) => const FeatureScreen(title: 'Automation', description: 'Create rules, automatic replies and scheduled tasks.', icon: Icons.account_tree_outlined)),
      GoRoute(path: '/notifications', builder: (_, _) => const FeatureScreen(title: 'Notifications', description: 'Configure alerts for bot activity and connection events.', icon: Icons.notifications_outlined)),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(path: '/diagnostics', builder: (_, _) => const FeatureScreen(title: 'Diagnostics', description: 'Inspect TDLib status, network state, runtime health and logs.', icon: Icons.monitor_heart_outlined)),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
