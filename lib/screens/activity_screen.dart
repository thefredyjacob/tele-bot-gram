import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tdlib/tdlib.dart' as td;

import '../providers/bot_providers.dart';
import 'nav_shell.dart';

class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final updates = ref.watch(tdlibServiceProvider).updates;
    return NavShell(
      currentIndex: 2,
      body: StreamBuilder<td.Update>(
        stream: updates,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('TDLib stream error: ' + snapshot.error.toString()));
          }
          if (!snapshot.hasData) {
            return const Center(
              child: Text('Waiting for TDLib updates…'),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Card(
                child: ListTile(
                  leading: const Icon(Icons.bolt),
                  title: Text(snapshot.data!.getConstructor()),
                  subtitle: const Text('Latest TDLib update'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
