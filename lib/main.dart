import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'providers/bot_providers.dart';
import 'router.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterForegroundTask.initCommunicationPort();
  
  final storage = const FlutterSecureStorage();
  final apiId = await storage.read(key: 'api_id');
  final apiHash = await storage.read(key: 'api_hash');
  final token = await storage.read(key: 'bot_token');

  final container = ProviderContainer();
  if (apiId != null && apiHash != null && token != null) {
    container.read(tdlibServiceProvider).initialize(apiId, apiHash, token);
  }

  runApp(UncontrolledProviderScope(container: container, child: const App()));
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
