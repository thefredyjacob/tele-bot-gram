import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tdlib/td_api.dart' as td_api;

import '../providers/bot_providers.dart';
import '../theme.dart';
import 'nav_shell.dart';

class BotProfileScreen extends ConsumerStatefulWidget {
  const BotProfileScreen({super.key});

  @override
  ConsumerState<BotProfileScreen> createState() => _BotProfileScreenState();
}

class _BotProfileScreenState extends ConsumerState<BotProfileScreen> {
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _shortDescription = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  bool _canEdit = false;
  String? _error;
  int? _botId;
  String _username = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final service = ref.read(tdlibServiceProvider);
      final bot = await service.getMe();
      final canEdit = bot.type is td_api.UserTypeBot && (bot.type as td_api.UserTypeBot).canBeEdited;
      final usernames = bot.usernames?.activeUsernames ?? const <String>[];
      var name = '${bot.firstName} ${bot.lastName}'.trim();
      var description = '';
      var shortDescription = '';

      if (canEdit) {
        final values = await Future.wait([
          service.getBotName(),
          service.getBotDescription(),
          service.getBotShortDescription(),
        ]);
        if (values[0].isNotEmpty) name = values[0];
        description = values[1];
        shortDescription = values[2];
      }

      if (!mounted) return;
      _name.text = name;
      _description.text = description;
      _shortDescription.text = shortDescription;
      setState(() {
        _botId = bot.id;
        _username = usernames.isEmpty ? '' : usernames.first;
        _canEdit = canEdit;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
  }

  Future<void> _save() async {
    if (!_canEdit) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final service = ref.read(tdlibServiceProvider);
      await service.setBotName(_name.text.trim());
      await service.setBotDescription(_description.text.trim());
      await service.setBotShortDescription(_shortDescription.text.trim());
      ref.invalidate(botInfoProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bot profile updated on Telegram.')),
      );
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _shortDescription.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return NavShell(
      currentIndex: 3,
      title: 'Bot Profile',
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 36,
                            backgroundColor: AppColors.accent.withValues(alpha: 0.12),
                            child: const Icon(Icons.smart_toy, size: 36, color: AppColors.accent),
                          ),
                          const SizedBox(height: 12),
                          Text(_username.isEmpty ? 'Username not available' : '@$_username', style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 4),
                          Text(_botId == null ? '' : 'Bot ID: $_botId', style: const TextStyle(color: AppColors.meta)),
                          const SizedBox(height: 8),
                          Chip(
                            avatar: Icon(_canEdit ? Icons.verified_user_outlined : Icons.lock_outline, size: 16),
                            label: Text(_canEdit ? 'Profile editing available' : 'Read-only profile'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_error != null)
                    Card(child: Padding(padding: const EdgeInsets.all(12), child: Text(_error!, style: const TextStyle(color: AppColors.danger)))),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(4, 16, 4, 8),
                    child: Text('Public bot information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  ),
                  TextField(controller: _name, enabled: _canEdit && !_saving, maxLength: 64, decoration: const InputDecoration(labelText: 'Bot name')),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _description,
                    enabled: _canEdit && !_saving,
                    maxLength: 512,
                    maxLines: 4,
                    decoration: const InputDecoration(labelText: 'Description', helperText: 'Shown in the chat when it is empty.'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _shortDescription,
                    enabled: _canEdit && !_saving,
                    maxLength: 120,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Short description', helperText: 'Shown on the bot profile and when sharing the bot.'),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: !_canEdit || _saving ? null : _save,
                    icon: _saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.save_outlined),
                    label: Text(_saving ? 'Saving…' : 'Save profile'),
                    style: FilledButton.styleFrom(backgroundColor: AppColors.accent, minimumSize: const Size.fromHeight(50)),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(onPressed: _loading ? null : _load, icon: const Icon(Icons.refresh), label: const Text('Refresh from Telegram')),
                ],
              ),
            ),
    );
  }
}
