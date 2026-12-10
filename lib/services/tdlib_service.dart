import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:tdlib/td_lifecycle.dart' as td_lifecycle;
import 'package:tdlib/tdlib.dart' as td;

class TdlibService extends ChangeNotifier {
  static const _storage = FlutterSecureStorage();
  static const _databaseKeyName = 'tdlib_database_key_v1';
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
  String authorizationStep = 'initializing';
  String? lastError;

  Stream<bool> get authState => _authController.stream;
  Stream<td.Update> get updates =>
      _client?.updates ?? const Stream<td.Update>.empty();

  Future<void> initialize(String apiId, String apiHash) =>
      _start(apiId, apiHash);

  Future<void> initializeWithBotToken(
    String apiId,
    String apiHash,
    String botToken,
  ) async {
    if (botToken.trim().isEmpty) {
      throw const FormatException('Bot token is required.');
    }
    _botToken = botToken.trim();
    await _start(apiId, apiHash);
  }

  Future<void> _start(String apiId, String apiHash) async {
    final parsedApiId = int.tryParse(apiId.trim());
    if (parsedApiId == null || parsedApiId <= 0) {
      throw const FormatException('API ID must be a positive number.');
    }
    if (apiHash.trim().isEmpty) {
      throw const FormatException('API Hash is required.');
    }
    if (_client != null && !_client!.isClosed) return;

    lastError = null;
    isInitializing = true;
    isAuthenticated = false;
    authorizationStatus = 'Starting TDLib…';
    _parametersSubmitted = false;
    _tokenSubmitted = false;
    _notify();

    _tdlib = await td.Tdlib.start();
    _lifecycle = td_lifecycle.TdLifecycle(_tdlib!);
    _client = _tdlib!.createClient();
    _authorizationSubscription = _client!.authorizationStates.listen(
      (state) => unawaited(_handleAuthorizationState(
        state,
        apiId: parsedApiId,
        apiHash: apiHash.trim(),
      )),
      onError: _reportError,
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
        authorizationStep = 'initializing';
        authorizationStatus = 'Configuring secure Telegram session…';
        _notify();
        final directory = await getApplicationSupportDirectory();
        var databaseKey = await _storage.read(key: _databaseKeyName);
        if (databaseKey == null) {
          final bytes = List<int>.generate(32, (_) => Random.secure().nextInt(256));
          databaseKey = base64UrlEncode(bytes);
          await _storage.write(key: _databaseKeyName, value: databaseKey);
        }
        await client.api.setTdlibParameters(
          databaseDirectory: '${directory.path}/tdlib/database',
          filesDirectory: '${directory.path}/tdlib/files',
          databaseEncryptionKey: databaseKey,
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
        _parametersSubmitted = true;
      } else if (state is td.AuthorizationStateWaitPhoneNumber) {
        if (!_parametersSubmitted) {
          authorizationStep = 'initializing';
          authorizationStatus = 'Waiting for TDLib initialization…';
          _notify();
          return;
        }
        final token = _botToken;
        if (token != null && !_tokenSubmitted) {
          _tokenSubmitted = true;
          authorizationStatus = 'Authenticating bot token…';
          _notify();
          await client.api.checkAuthenticationBotToken(token: token);
        } else {
          authorizationStep = 'phone';
          authorizationStatus = 'Enter your Telegram phone number.';
          _notify();
        }
      } else if (state is td.AuthorizationStateWaitCode) {
        authorizationStep = 'code';
        authorizationStatus = 'Enter the code sent by Telegram.';
        _notify();
      } else if (state is td.AuthorizationStateWaitPassword) {
        authorizationStep = 'password';
        authorizationStatus = 'Enter your Telegram two-step verification password.';
        _notify();
      } else if (state is td.AuthorizationStateWaitEmailAddress) {
        authorizationStep = 'email';
        authorizationStatus = 'Telegram requires an email address.';
        _notify();
      } else if (state is td.AuthorizationStateWaitEmailCode) {
        authorizationStep = 'emailCode';
        authorizationStatus = 'Enter the email verification code.';
        _notify();
      } else if (state is td.AuthorizationStateWaitRegistration) {
        authorizationStep = 'registration';
        authorizationStatus = 'This phone number needs Telegram registration.';
        _notify();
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

  Future<void> submitPhoneNumber(String phoneNumber) async {
    if (!_parametersSubmitted) {
      throw StateError('TDLib is still initializing. Wait until the phone number prompt is ready.');
    }
    if (phoneNumber.trim().isEmpty) {
      throw const FormatException('Phone number is required.');
    }
    await _client!.api.setAuthenticationPhoneNumber(
      phoneNumber: phoneNumber.trim(),
    );
  }

  Future<void> submitCode(String code) async {
    if (code.trim().isEmpty) {
      throw const FormatException('Authentication code is required.');
    }
    await _client!.api.checkAuthenticationCode(code: code.trim());
  }

  Future<void> submitPassword(String password) async {
    if (password.isEmpty) {
      throw const FormatException('Two-step verification password is required.');
    }
    await _client!.api.checkAuthenticationPassword(password: password);
  }

  Future<void> submitEmail(String email) async {
    if (email.trim().isEmpty) throw const FormatException('Email is required.');
    await _client!.api.setAuthenticationEmailAddress(emailAddress: email.trim());
  }

  Future<void> submitEmailCode(String code) async {
    if (code.trim().isEmpty) throw const FormatException('Email code is required.');
    await _client!.api.checkAuthenticationEmailCode(
      code: td.EmailAddressAuthenticationCode(code: code.trim()),
    );
  }

  Future<td.User> getMe() async {
    _requireAuthenticated();
    return _client!.api.getMe();
  }

  Future<String> getBotName() async {
    _requireAuthenticated();
    final bot = await getMe();
    return (await _client!.api.getBotName(
      botUserId: bot.id,
      languageCode: '',
    )).text;
  }

  Future<String> getBotDescription() async {
    _requireAuthenticated();
    final bot = await getMe();
    return (await _client!.api.getBotInfoDescription(
      botUserId: bot.id,
      languageCode: '',
    )).text;
  }

  Future<String> getBotShortDescription() async {
    _requireAuthenticated();
    final bot = await getMe();
    return (await _client!.api.getBotInfoShortDescription(
      botUserId: bot.id,
      languageCode: '',
    )).text;
  }

  Future<List<td.BotCommand>> getCommands() async {
    _requireAuthenticated();
    return (await _client!.api.getCommands(languageCode: '')).commands;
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
    await _client!.api.setBotInfoDescription(
      botUserId: bot.id,
      description: description,
    );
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
    if (engine != null) await engine.close().timeout(const Duration(seconds: 30));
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
      throw StateError('Connect to Telegram first.');
    }
  }

  void _reportError(Object error, [StackTrace? stackTrace]) {
    lastError = error.toString();
    isInitializing = false;
    authorizationStatus = 'Connection error';
    if (!_authController.isClosed && stackTrace != null) {
      _authController.addError(error, stackTrace);
    }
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
