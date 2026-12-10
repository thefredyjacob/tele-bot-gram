import 'package:flutter_test/flutter_test.dart';
import 'package:tele_bot_gram/models/managed_bot.dart';

void main() {
  const discoveredA = ManagedBot(
    id: 101,
    displayName: 'Alpha',
    username: 'alpha_bot',
    source: BotRegistrationSource.discovered,
  );
  const discoveredB = ManagedBot(
    id: 202,
    displayName: 'Beta',
    username: 'beta_bot',
    source: BotRegistrationSource.discovered,
  );
  const manual = ManagedBot(
    id: 303,
    displayName: 'Manual',
    username: 'manual_bot',
    source: BotRegistrationSource.manual,
  );

  test('round-trips bot identity and local preferences', () {
    final original = discoveredA.copyWith(isPinned: true, notes: 'Primary');
    final decoded = BotInventory.decode(BotInventory.encode([original]));

    expect(decoded, hasLength(1));
    expect(decoded.single.id, original.id);
    expect(decoded.single.username, original.username);
    expect(decoded.single.isPinned, isTrue);
    expect(decoded.single.notes, 'Primary');
  });

  test('reconciliation preserves local preferences and manual entries', () {
    final current = [
      discoveredA.copyWith(isPinned: true, notes: 'Keep this'),
      manual,
    ];

    final merged = BotInventory.reconcile(
      current: current,
      discovered: [discoveredA.copyWith(displayName: 'Alpha renamed'), discoveredB],
    );

    expect(merged.map((bot) => bot.id), [101, 202, 303]);
    expect(merged.first.displayName, 'Alpha renamed');
    expect(merged.first.isPinned, isTrue);
    expect(merged.first.notes, 'Keep this');
    expect(merged.any((bot) => bot.id == 303), isTrue);
  });

  test('keeps missing discovered bots as unavailable, not deleted', () {
    final merged = BotInventory.reconcile(
      current: [discoveredA.copyWith(isPinned: true)],
      discovered: [discoveredB],
    );

    final stale = merged.singleWhere((bot) => bot.id == 101);
    expect(stale.isAvailable, isFalse);
    expect(stale.isPinned, isTrue);
  });

  test('rejects duplicate inventory identities', () {
    expect(
      () => BotInventory.decode(
        BotInventory.encode([discoveredA, discoveredA]),
      ),
      throwsFormatException,
    );
  });
}
