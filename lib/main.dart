import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'providers/bot_providers.dart';
import 'router.dart';
import 'services/foreground_service.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterForegroundTask.initCommunicationPort();
  BotBackgroundService.initialize();

  const storage = FlutterSecureStorage();
  final apiId = await storage.read(key: 'api_id');
  final apiHash = await storage.read(key: 'api_hash');
  final token = await storage.read(key: 'bot_token');

  final container = ProviderContainer();
  if (apiId != null && apiHash != null && token != null) {
    try {
      await container
          .read(tdlibServiceProvider)
          .initialize(apiId, apiHash, token);
    } catch (error) {
      debugPrint('TDLib startup failed: $error');
    }
  }

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const App(),
    ),
  );
}

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Tele Bot Gram',
      theme: buildTheme(),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
