import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:tdlib/td_lifecycle.dart' as td_lifecycle;
import 'package:tdlib/tdlib.dart' as td;

/// Owns the process-wide TDLib engine and the bot's single client.
class TdlibService extends ChangeNotifier {
  td.Tdlib? _tdlib;
  td.TdClient? _client;
  td_lifecycle.TdLifecycle? _lifecycle;
  StreamSubscription<td.AuthorizationState>? _authorizationSubscription;
  final StreamController<bool> _authController =
      StreamController<bool>.broadcast();

  String? _botToken;
  bool _parametersSubmitted = false;
  bool _tokenSubmitted = false;
  bool _disposed = false;

  bool isAuthenticated = false;
  bool isInitializing = false;
  String authorizationStatus = 'Not connected';
  String? lastError;

  Stream<bool> get authState => _authController.stream;

  Stream<td.Update> get updates =>
      _client?.updates ?? const Stream<td.Update>.empty();

  Future<void> initialize(
    String apiId,
    String apiHash,
    String botToken,
  ) async {
    final parsedApiId = int.tryParse(apiId.trim());
    if (parsedApiId == null || parsedApiId <= 0) {
      throw const FormatException('API ID must be a positive number.');
    }
    if (apiHash.trim().isEmpty || botToken.trim().isEmpty) {
      throw const FormatException('API Hash and bot token are required.');
    }

    final existingClient = _client;
    if (existingClient != null && !existingClient.isClosed) {
      _botToken = botToken.trim();
      final currentState = existingClient.authorizationState;
      if (currentState is td.AuthorizationStateWaitTdlibParameters) {
        _parametersSubmitted = false;
        await _handleAuthorizationState(
          currentState,
          apiId: parsedApiId,
          apiHash: apiHash.trim(),
        );
      } else if (currentState is td.AuthorizationStateWaitPhoneNumber) {
        _tokenSubmitted = true;
        await existingClient.api.checkAuthenticationBotToken(token: _botToken!);
      }
      return;
    }

    lastError = null;
    isInitializing = true;
    authorizationStatus = 'Starting TDLib…';
    _notify();
    _botToken = botToken.trim();
    _parametersSubmitted = false;
    _tokenSubmitted = false;

    _tdlib = await td.Tdlib.start();
    _lifecycle = td_lifecycle.TdLifecycle(_tdlib!);
    _client = _tdlib!.createClient();

    _authorizationSubscription = _client!.authorizationStates.listen(
      (state) => unawaited(_handleAuthorizationState(
        state,
        apiId: parsedApiId,
        apiHash: apiHash.trim(),
      )),
      onError: (Object error, StackTrace stackTrace) {
        _reportError(error, stackTrace);
      },
    );
  }

  Future<void> _handleAuthorizationState(
    td.AuthorizationState state, {
    required int apiId,
    required String apiHash,
  }) async {
    final client = _client;
    if (client == null || client.isClosed) return;

    try {
      if (state is td.AuthorizationStateWaitTdlibParameters &&
          !_parametersSubmitted) {
        _parametersSubmitted = true;
        authorizationStatus = 'Configuring TDLib database…';
        _notify();
        final directory = await getApplicationSupportDirectory();
        await client.api.setTdlibParameters(
          databaseDirectory: '${directory.path}/tdlib/database',
          filesDirectory: '${directory.path}/tdlib/files',
          databaseEncryptionKey: '',
          useFileDatabase: true,
          useChatInfoDatabase: true,
          useMessageDatabase: true,
          useSecretChats: false,
          apiId: apiId,
          apiHash: apiHash,
          systemLanguageCode: 'en',
          deviceModel: 'Tele Bot Gram',
          systemVersion: 'Android',
          applicationVersion: '1.0.0',
        );
      } else if (state is td.AuthorizationStateWaitPhoneNumber &&
          !_tokenSubmitted) {
        final token = _botToken;
        if (token == null) {
          throw StateError('No Telegram bot token is available.');
        }
        _tokenSubmitted = true;
        authorizationStatus = 'Authenticating bot token…';
        _notify();
        try {
          await client.api.checkAuthenticationBotToken(token: token);
        } catch (error) {
          _tokenSubmitted = false;
          rethrow;
        }
      } else if (state is td.AuthorizationStateReady) {
        isAuthenticated = true;
        isInitializing = false;
        authorizationStatus = 'Connected';
        lastError = null;
        if (!_authController.isClosed) _authController.add(true);
        _notify();
      } else if (state is td.AuthorizationStateClosing) {
        authorizationStatus = 'Closing TDLib…';
        _notify();
      } else if (state is td.AuthorizationStateClosed) {
        isAuthenticated = false;
        isInitializing = false;
        authorizationStatus = 'Disconnected';
        if (!_authController.isClosed) _authController.add(false);
        _notify();
      }
    } catch (error, stackTrace) {
      isInitializing = false;
      _reportError(error, stackTrace);
    }
  }

  Future<td.User> getMe() async {
    _requireAuthenticated();
    return _client!.api.getMe();
  }

  Future<String> getBotName() async {
    _requireAuthenticated();
    final bot = await getMe();
    final result = await _client!.api.getBotName(
      botUserId: bot.id,
      languageCode: '',
    );
    return result.text;
  }

  Future<String> getBotDescription() async {
    _requireAuthenticated();
    final bot = await getMe();
    final result = await _client!.api.getBotInfoDescription(
      botUserId: bot.id,
      languageCode: '',
    );
    return result.text;
  }

  Future<String> getBotShortDescription() async {
    _requireAuthenticated();
    final bot = await getMe();
    final result = await _client!.api.getBotInfoShortDescription(
      botUserId: bot.id,
      languageCode: '',
    );
    return result.text;
  }

  Future<List<td.BotCommand>> getCommands() async {
    _requireAuthenticated();
    final result = await _client!.api.getCommands(languageCode: '');
    return result.commands;
  }

  Future<void> setCommands(List<td.BotCommand> commands) async {
    _requireAuthenticated();
    await _client!.api.setCommands(commands: commands);
  }

  Future<void> setBotName(String name) async {
    _requireAuthenticated();
    final bot = await getMe();
    await _client!.api.setBotName(botUserId: bot.id, name: name);
  }

  Future<void> setBotDescription(String description) async {
    _requireAuthenticated();
    final bot = await getMe();
    await _client!.api.setBotInfoDescription(botUserId: bot.id, description: description);
  }

  Future<void> setBotShortDescription(String description) async {
    _requireAuthenticated();
    final bot = await getMe();
    await _client!.api.setBotInfoShortDescription(
      botUserId: bot.id,
      shortDescription: description,
    );
  }

  Future<void> logout() async {
    final client = _client;
    final engine = _tdlib;
    authorizationStatus = 'Disconnecting…';
    _notify();
    if (client != null && !client.isClosed) {
      await client.api.logOut().timeout(const Duration(seconds: 30));
      await client.done.timeout(const Duration(seconds: 30));
    }
    _lifecycle?.dispose();
    _lifecycle = null;
    await _authorizationSubscription?.cancel();
    _authorizationSubscription = null;
    if (engine != null) {
      await engine.close().timeout(const Duration(seconds: 30));
    }
    _client = null;
    _tdlib = null;
    _botToken = null;
    isAuthenticated = false;
    isInitializing = false;
    authorizationStatus = 'Disconnected';
    if (!_authController.isClosed) _authController.add(false);
    _notify();
  }

  void _requireAuthenticated() {
    if (!isAuthenticated || _client == null || _client!.isClosed) {
      throw StateError('Connect to the Telegram bot first.');
    }
  }

  void _reportError(Object error, StackTrace stackTrace) {
    lastError = error.toString();
    isInitializing = false;
    authorizationStatus = 'Connection error';
    if (!_authController.isClosed) _authController.addError(error, stackTrace);
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _lifecycle?.dispose();
    _authorizationSubscription?.cancel();
    final engine = _tdlib;
    if (engine != null) unawaited(engine.close());
    _authController.close();
    super.dispose();
  }
}
