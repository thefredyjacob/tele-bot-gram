import 'package:flutter/material.dart';

class AppColors {
  static const bg = Color(0xFFF6F7F9);
  static const surface = Color(0xFFFFFFFF);
  static const accent = Color(0xFF2356E0);
  static const text = Color(0xFF0F1115);
  static const meta = Color(0xFF6B7280);
  static const danger = Color(0xFFDC2626);
  static const success = Color(0xFF16A34A);
}

ThemeData buildTheme() {
  final base = ThemeData.light(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: base.colorScheme.copyWith(primary: AppColors.accent, surface: AppColors.surface),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.bg, elevation: 0, centerTitle: false,
      foregroundColor: AppColors.text,
      titleTextStyle: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: AppColors.text),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface, elevation: 0,
EOF;),contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),rSide: BorderSide.none),
Resolving dependencies...
Downloading packages...
+ args 2.7.0
+ code_assets 2.2.0
+ crypto 3.0.8
  cupertino_icons 1.0.9 (2.0.0 available)
+ ffi 2.2.0
+ ffi_leak_tracker 0.1.2
+ file 7.0.1
+ fixnum 1.1.1
+ flutter_foreground_task 11.0.3
+ flutter_riverpod 3.5.0
+ flutter_secure_storage 11.2.0
+ flutter_secure_storage_darwin 0.4.3
+ flutter_secure_storage_linux 3.0.3
+ flutter_secure_storage_platform_interface 2.1.1
+ flutter_secure_storage_web 2.1.1
+ flutter_secure_storage_windows 4.2.2
+ flutter_web_plugins 0.0.0 from sdk flutter
+ go_router 18.2.0
+ hooks 2.2.0
+ jni 1.2.1
+ jni_flutter 1.1.0
+ jni_util 1.0.0
+ js 0.6.7 (0.7.2 available)
+ logging 1.3.0
  material_color_utilities 0.13.0 (0.13.1 available)
+ objective_c 9.6.4
+ package_config 3.0.0
+ path_provider 2.1.6
+ path_provider_android 2.3.1
+ path_provider_foundation 2.6.0
+ path_provider_linux 2.2.2
+ path_provider_platform_interface 2.1.3
+ path_provider_windows 2.3.0
+ platform 3.2.0
+ plugin_platform_interface 2.1.8
+ pub_semver 2.2.1
+ record_use 1.1.1
+ riverpod 3.5.0
+ shared_preferences 2.5.6
+ shared_preferences_android 2.5.5
+ shared_preferences_foundation 2.6.2
+ shared_preferences_linux 2.4.1
+ shared_preferences_platform_interface 2.4.2
+ shared_preferences_web 2.4.3
+ shared_preferences_windows 2.4.1
+ state_notifier 1.0.0
+ tdlib 1.8.56 (1.8.71+1 available)
  test_api 0.7.14 (0.7.16 available)
+ uuid 4.6.0
  vector_math 2.4.3 (2.4.4 available)
+ web 1.1.2
+ win32 6.4.0
+ xdg_directories 1.1.0
+ yaml 3.1.4
Changed 50 dependencies!
6 packages have newer versions incompatible with dependency constraints.
Try `flutter pub outdated` for more information.
@thefredyjacob ➜ /workspaces/tele-bot-gram (dev) $ flutter pub outdated
Showing outdated packages.
[*] indicates versions that are not the latest available.

Package Name              Current  Upgradable  Resolvable  Latest    

direct dependencies:     
cupertino_icons           *1.0.9   *1.0.9      2.0.0       2.0.0     
tdlib                     *1.8.56  *1.8.56     *1.8.56     1.8.71+1  

dev_dependencies: all up-to-date.

transitive dependencies: 
js                        *0.6.7   *0.6.7      *0.6.7      0.7.2     (discontinued)  
material_color_utilities  *0.13.0  *0.13.0     *0.13.0     0.13.1    
test_api                  *0.7.14  *0.7.14     *0.7.14     0.7.16    
vector_math               *2.4.3   2.4.4       2.4.4       2.4.4     

1 upgradable dependency is locked (in pubspec.lock) to an older version.
To update it, use `flutter pub upgrade`.

1 dependency is constrained to a version that is older than a resolvable version.
To update it, edit pubspec.yaml, or run `flutter pub upgrade --major-versions`.

js
    Package js has been discontinued. See https://dart.dev/go/package-discontinue
@thefredyjacob ➜ /workspaces/tele-bot-gram (dev) $ 
cat > lib/services/tdlib_service.dart << 'EOF'
import 'dart:async';
import 'package:tdlib/td_api.dart' as td;
import 'package:tdlib/tdlib.dart';
import 'package:path_provider/path_provider.dart';

class TdlibService {
  late final Tdlib _tdlib;
  late final Client _client;
  
  final _authController = StreamController<bool>.broadcast();
  Stream<bool> get authState => _authController.stream;

  bool isAuthenticated = false;

  Future<void> initialize(String apiId, String apiHash, String botToken) async {
    _tdlib = await Tdlib.start();
    _client = _tdlib.createClient();

    _client.updates.listen((update) async {
      if (update is td.UpdateAuthorizationState) {
        final state = update.authorizationState;
        
        if (state is td.AuthorizationStateWaitTdlibParameters) {
          final dir = await getApplicationDocumentsDirectory();
          await _client.api.setTdlibParameters(
            apiId: int.parse(apiId),
            apiHash: apiHash,
            databaseDirectory: '${dir.path}/tdlib_db',
            filesDirectory: '${dir.path}/tdlib_files',
            useMessageDatabase: true,
            useSecretChats: false,
            systemLanguageCode: 'en',
            deviceModel: 'Android Bot Manager',
            systemVersion: '1.0',
            applicationVersion: '1.0',
          );
        } 
        else if (state is td.AuthorizationStateWaitPhoneNumber || state is td.AuthorizationStateWaitCode) {
          await _client.api.checkAuthenticationBotToken(token: botToken);
        } 
        else if (state is td.AuthorizationStateReady) {
          isAuthenticated = true;
          _authController.add(true);
        } 
        else if (state is td.AuthorizationStateClosed) {
          isAuthenticated = false;
          _authController.add(false);
        }
      }
    });
  }

  Future<td.User> getMe() async {
    return await _client.api.getMe();
  }

  Future<List<td.BotCommand>> getCommands() async {
    final info = await _client.api.getMe();
    if (info.type is td.UserTypeBot) {
      return (info.type as td.UserTypeBot).commands;
    }
    return [];
  }

  Future<void> setCommands(List<td.BotCommand> commands) async {
    await _client.api.setCommands(commands: commands);
  }

  Future<void> setBotName(String name) async {
    await _client.api.setBotName(name: name);
  }

  Stream<td.Update> get updates => _client.updates;
}
