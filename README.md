# Tele Bot Gram

A native Flutter Android management console for Telegram bots, powered by TDLib.

## Development build

The `dev` branch is validated by GitHub Actions using Flutter 3.50.2 and Dart 3.14.2. The workflow runs Dart analysis, Flutter tests, and builds a release-mode APK. The APK is uploaded as the `tele-bot-gram-dev-apk` artifact for 14 days.

1. Open the repository's **Actions** tab.
2. Select the latest **Build Dev APK** run on `dev`.
3. Open the run's **Artifacts** section and download `tele-bot-gram-dev-apk`.
4. Extract the ZIP and sideload `app-release.apk` onto the Android device.

The development APK is signed with the debug key. Do not distribute it as a production release; configure a private release keystore before production distribution.

## Telegram credentials

The app uses TDLib. Obtain an API ID and API Hash from [my.telegram.org](https://my.telegram.org), then provide those values together with the bot token issued by BotFather. Credentials are stored using Android secure storage.

## Background operation

The app can request an Android foreground service and show an ongoing notification while TDLib is connected. This improves background process priority, but Android battery optimization, vendor task management, network availability, and OS restrictions can still interrupt the connection. It is not a guarantee of uninterrupted 24/7 hosting.

## Stack

- Flutter / Dart
- TDLib (MTProto)
- Riverpod
- go_router
- flutter_secure_storage
- flutter_foreground_task
