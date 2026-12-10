import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/managed_bot.dart';

/// Secure local persistence for the bot inventory and selection.
///
/// Bot tokens are deliberately not part of ManagedBot; they must be stored
/// separately under bot-specific secure-storage keys.
class BotInventoryRepository {
  BotInventoryRepository(this._storage);

  static const inventoryKey = 'managed_bot_inventory_v1';
  static const selectedBotIdKey = 'selected_managed_bot_id_v1';

  final FlutterSecureStorage _storage;

  Future<List<ManagedBot>> load() async {
    final encoded = await _storage.read(key: inventoryKey);
    if (encoded == null || encoded.isEmpty) return const [];
    return BotInventory.decode(encoded);
  }

  Future<void> save(List<ManagedBot> bots) async {
    await _storage.write(
      key: inventoryKey,
      value: BotInventory.encode(bots),
    );
  }

  Future<int?> loadSelectedBotId() async {
    final value = await _storage.read(key: selectedBotIdKey);
    return value == null ? null : int.tryParse(value);
  }

  Future<void> saveSelectedBotId(int? botId) async {
    if (botId == null) {
      await _storage.delete(key: selectedBotIdKey);
    } else {
      await _storage.write(
        key: selectedBotIdKey,
        value: botId.toString(),
      );
    }
  }

  Future<List<ManagedBot>> reconcileDiscovered(
    List<ManagedBot> discovered,
  ) async {
    final current = await load();
    final merged = BotInventory.reconcile(
      current: current,
      discovered: discovered,
    );
    await save(merged);
    return merged;
  }

  Future<void> removeLocalRegistration(int botId) async {
    final current = await load();
    final updated = current.where((bot) => bot.id != botId).toList();
    await save(updated);
    if (await loadSelectedBotId() == botId) {
      await saveSelectedBotId(null);
    }
    // This only removes local app data. It does not call Telegram.
  }
}
