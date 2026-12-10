import 'dart:convert';

enum BotRegistrationSource { discovered, manual }

/// Stable, application-owned identity for a Telegram bot.
///
/// A bot's Telegram user ID is the primary key. Never use a username as an
/// identity because usernames can change.
class ManagedBot {
  const ManagedBot({
    required this.id,
    required this.displayName,
    required this.source,
    this.username,
    this.isAvailable = true,
    this.isPinned = false,
    this.notes = '',
  });

  final int id;
  final String displayName;
  final String? username;
  final BotRegistrationSource source;
  final bool isAvailable;
  final bool isPinned;
  final String notes;

  ManagedBot copyWith({
    String? displayName,
    String? username,
    bool clearUsername = false,
    BotRegistrationSource? source,
    bool? isAvailable,
    bool? isPinned,
    String? notes,
  }) {
    return ManagedBot(
      id: id,
      displayName: displayName ?? this.displayName,
      username: clearUsername ? null : (username ?? this.username),
      source: source ?? this.source,
      isAvailable: isAvailable ?? this.isAvailable,
      isPinned: isPinned ?? this.isPinned,
      notes: notes ?? this.notes,
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'displayName': displayName,
        'username': username,
        'source': source.name,
        'isAvailable': isAvailable,
        'isPinned': isPinned,
        'notes': notes,
      };

  factory ManagedBot.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    final displayName = json['displayName'];
    final sourceName = json['source'];
    if (id is! int || id <= 0 || displayName is! String) {
      throw const FormatException('Invalid managed bot identity.');
    }
    final source = BotRegistrationSource.values
        .where((value) => value.name == sourceName)
        .firstOrNull;
    if (source == null) {
      throw const FormatException('Unknown bot registration source.');
    }
    final username = json['username'];
    final isAvailable = json['isAvailable'];
    final isPinned = json['isPinned'];
    final notes = json['notes'];
    return ManagedBot(
      id: id,
      displayName: displayName,
      username: username is String ? username : null,
      source: source,
      isAvailable: isAvailable is bool ? isAvailable : true,
      isPinned: isPinned is bool ? isPinned : false,
      notes: notes is String ? notes : '',
    );
  }
}

/// Inventory reconciliation is deterministic and independent of Telegram IO.
class BotInventory {
  const BotInventory._();

  static List<ManagedBot> reconcile({
    required List<ManagedBot> current,
    required List<ManagedBot> discovered,
  }) {
    final existingById = {for (final bot in current) bot.id: bot};
    final refreshedIds = <int>{};
    final result = <int, ManagedBot>{};

    for (final bot in discovered) {
      if (bot.source != BotRegistrationSource.discovered) {
        throw ArgumentError('Discovered results must use discovered source.');
      }
      if (!refreshedIds.add(bot.id)) {
        throw ArgumentError('Duplicate discovered bot ID: ${bot.id}');
      }
      final existing = existingById[bot.id];
      result[bot.id] = bot.copyWith(
        isPinned: existing?.isPinned ?? bot.isPinned,
        notes: existing?.notes ?? bot.notes,
        isAvailable: true,
      );
    }

    for (final existing in current) {
      if (result.containsKey(existing.id)) continue;
      if (existing.source == BotRegistrationSource.manual) {
        result[existing.id] = existing;
      } else {
        // Keep the record and its local preferences, but mark it stale so a
        // temporary discovery/API failure never silently deletes user data.
        result[existing.id] = existing.copyWith(isAvailable: false);
      }
    }

    final bots = result.values.toList()
      ..sort((a, b) {
        if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
        return a.displayName.toLowerCase().compareTo(
              b.displayName.toLowerCase(),
            );
      });
    return List.unmodifiable(bots);
  }

  static String encode(List<ManagedBot> bots) =>
      jsonEncode(bots.map((bot) => bot.toJson()).toList());

  static List<ManagedBot> decode(String value) {
    final decoded = jsonDecode(value);
    if (decoded is! List) {
      throw const FormatException('Bot inventory must be a JSON list.');
    }
    final bots = <ManagedBot>[];
    final ids = <int>{};
    for (final item in decoded) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Invalid bot inventory entry.');
      }
      final bot = ManagedBot.fromJson(item);
      if (!ids.add(bot.id)) {
        throw FormatException('Duplicate bot ID: ${bot.id}');
      }
      bots.add(bot);
    }
    return List.unmodifiable(bots);
  }
}
