import 'package:flutter_foreground_task/flutter_foreground_task.dart';

class BotBackgroundService {
  static Future<void> start() async {
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'tele_bot_gram',
        channelName: 'Bot Manager',
        channelDescription: 'Keeps the Telegram bot reachable',
      ),
      iosNotificationOptions: const IOSNotificationOptions(showNotification: true),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.repeat(5000),
        autoRunOnBoot: false,
        allowWakeLock: true,
        allowWifiLock: true,
      ),
    );
    await FlutterForegroundTask.startService(
      notificationTitle: 'Bot Manager is running',
      notificationText: 'Your Telegram bot is reachable',
    );
  }

  static Future<void> stop() async {
    await FlutterForegroundTask.stopService();
  }
}
