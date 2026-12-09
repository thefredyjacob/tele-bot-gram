import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tdlib/tdlib.dart' as td;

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
  bool _loaded = false;
  bool _saving = false;

  Future<void> _showCommandDialog({int? editIndex}) async {
    final existing = editIndex == null ? null : _local[editIndex];
    final commandController = TextEditingController(
      text: existing?.command ?? '',
    );
    final descriptionController = TextEditingController(
      text: existing?.description ?? '',
    );

    final result = await showDialog<td.BotCommand>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(existing == null ? 'Add command' : 'Edit command'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: commandController,
              decoration: const InputDecoration(
                labelText: 'Command',
                hintText: 'start',
                prefixText: '/',
              ),
              textCapitalization: TextCapitalization.none,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(labelText: 'Description'),
              maxLength: 256,
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final command = commandController.text.trim().replaceFirst(
                    RegExp(r'^/'),
                    '',
                  );
              final description = descriptionController.text.trim();
              if (!RegExp(r'^[a-z0-9_]{1,32}$').hasMatch(command) ||
                  description.isEmpty ||
                  description.length > 256) {
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Use 1–32 lowercase letters, digits or underscores, and a description.',
                    ),
                  ),
                );
                return;
              }
              Navigator.pop(
                dialogContext,
                td.BotCommand(command: command, description: description),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    commandController.dispose();
    descriptionController.dispose();

    if (result == null || !mounted) return;
    setState(() {
      if (editIndex == null) {
        _local.add(result);
      } else {
        _local[editIndex] = result;
      }
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ref.read(tdlibServiceProvider).setCommands(_local);
      ref.invalidate(botCommandsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bot commands saved.')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save commands: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(botCommandsProvider, (previous, next) {
      next.whenData((commands) {
        if (!_loaded && mounted) {
          _loaded = true;
          setState(() => _local = List<td.BotCommand>.of(commands));
        }
      });
    });

    final commands = ref.watch(botCommandsProvider);
    return NavShell(
      currentIndex: 1,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCommandDialog(),
        backgroundColor: AppColors.accent,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: commands.isLoading && !_loaded
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: _local.isEmpty
                      ? const Center(child: Text('No bot commands yet.'))
                      : ListView.builder(
                          padding: const EdgeInsets.only(top: 8, bottom: 8),
                          itemCount: _local.length,
                          itemBuilder: (context, index) {
                            final command = _local[index];
                            return Card(
                              child: ListTile(
                                onTap: () => _showCommandDialog(
                                  editIndex: index,
                                ),
                                title: Text('/' + command.command),
                                subtitle: Text(command.description),
                                trailing: IconButton(
                                  tooltip: 'Delete command',
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: AppColors.danger,
                                  ),
                                  onPressed: () {
                                    setState(() => _local.removeAt(index));
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: FilledButton(
                    onPressed: _saving ? null : _save,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      minimumSize: const Size.fromHeight(52),
                    ),
                    child: _saving
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Save to Telegram'),
                  ),
                ),
              ],
            ),
    );
  }
}
