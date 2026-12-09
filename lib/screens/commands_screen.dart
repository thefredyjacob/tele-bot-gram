import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tdlib/td_api.dart' as td;
import '../providers/bot_providers.dart';
import '../theme.dart';
import 'nav_shell.dart';

class CommandsScreen extends ConsumerStatefulWidget {
  const CommandsScreen({super.key});
  @override
  ConsumerState<CommandsScreen> createState() => _CommandsScreenState();
}

class _CommandsScreenState extends ConsumerState<CommandsScreen> {
  List<td.BotCommand> _local = [];

  Future<void> _addCommand() async {
    final cmd = TextEditingController();
    final desc = TextEditingController();
    final res = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
      title: const Text('Add Command'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: cmd, decoration: const InputDecoration(hintText: 'command')),
        const SizedBox(height: 8),
        TextField(controller: desc, decoration: const InputDecoration(hintText: 'description')),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: () {
          if (cmd.text.isNotEmpty) {
            setState(() => _local.add(td.BotCommand(command: cmd.text, description: desc.text)));
            Navigator.pop(context);
          }
        }, child: const Text('Add')),
      ],
    ));
  }

  Future<void> _save() async {
    await ref.read(tdlibServiceProvider).setCommands(_local);
    ref.invalidate(botCommandsProvider);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved')));
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(botCommandsProvider);
    async.whenData((v) { if (_local.isEmpty) _local = [...v]; });
    return NavShell(
      currentIndex: 1,
      floatingActionButton: FloatingActionButton(onPressed: _addCommand, backgroundColor: AppColors.accent, child: const Icon(Icons.add, color: Colors.white)),
      body: Column(
        children: [
          Expanded(child: ListView.builder(
            itemCount: _local.length,
            itemBuilder: (_, i) => Card(
              child: ListTile(
                title: Text('/${_local[i].command}'),
                subtitle: Text(_local[i].description),
                trailing: IconButton(icon: const Icon(Icons.delete), onPressed: () => setState(() => _local.removeAt(i))),
              ),
            ),
          )),
          Padding(padding: const EdgeInsets.all(16), child: FilledButton(onPressed: _save, style: FilledButton.styleFrom(backgroundColor: AppColors.accent, minimumSize: const Size.fromHeight(52)), child: const Text('Save to TDLib'))),
        ],
      ),
    );
  }
}
