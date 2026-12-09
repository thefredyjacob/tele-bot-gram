import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tdlib/td_api.dart' as td;
import '../providers/bot_providers.dart';
import '../theme.dart';
import 'nav_shell.dart';

class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stream = ref.read(tdlibServiceProvider).updates;
    return NavShell(
      currentIndex: 2,
      body: StreamBuilder<td.Update>(
        stream: stream,
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          return ListView(
            children: [
              Card(child: ListTile(title: Text(snap.data.runtimeType.toString()), subtitle: const Text('Raw TDLib Update'))),
            ],
          );
        },
      ),
    );
  }
}
