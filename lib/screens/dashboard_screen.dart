import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tdlib/td_api.dart' as td;
import '../providers/bot_providers.dart';
import '../theme.dart';
import 'nav_shell.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(botInfoProvider);
    return NavShell(
      currentIndex: 0,
      body: info.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (bot) => bot == null ? const SizedBox() : ListView(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('@${bot.usernames?.activeUsernames.first ?? ''}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
                    Text(bot.firstName, style: const TextStyle(color: AppColors.meta)),
                    const SizedBox(height: 16),
                    Text('ID: ${bot.id}', style: const TextStyle(color: AppColors.meta)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
