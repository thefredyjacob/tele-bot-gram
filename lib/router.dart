import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'providers/bot_providers.dart';
import 'screens/activity_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/commands_screen.dart';
import 'screens/dashboard_screen.dart';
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
      GoRoute(path: '/auth', builder: (_, __) => const AuthScreen()),
      GoRoute(path: '/dashboard', builder: (_, __) => const DashboardScreen()),
      GoRoute(path: '/commands', builder: (_, __) => const CommandsScreen()),
      GoRoute(path: '/activity', builder: (_, __) => const ActivityScreen()),
      GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
