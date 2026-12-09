# Tele Bot Gram

**Tele Bot Gram** is a Flutter application for managing Telegram bots from an Android device. It uses [TDLib](https://github.com/tdlib/td) to communicate with Telegram and provides a mobile interface for bot setup, profile management, command configuration, and runtime monitoring.

> **Project status:** Active development. Android is the current development target. Features and background reliability must be validated on a physical device before being considered production-ready.

## What it aims to provide

- **Telegram connection and session handling** — configure Telegram application credentials and connect the bot.
- **Bot dashboard** — a central place to access bot information and management features.
- **Bot profile management** — retrieve and manage the bot profile.
- **Command management** — retrieve, edit, and save the bot's command list.
- **Activity and status visibility** — inspect bot/runtime activity as the monitoring module evolves.
- **Background operation** — use an Android foreground service while the Telegram client is active.
- **Secure local storage** — keep sensitive configuration in Android secure storage rather than source code.

The exact availability of individual features depends on the current application build.

## Technology

| Area | Technology |
|---|---|
| App framework | Flutter |
| Language | Dart |
| Telegram integration | TDLib (`tdlib`) |
| State management | Riverpod |
| Navigation | go_router |
| Secure storage | flutter_secure_storage |
| Background execution | flutter_foreground_task |
| File/system paths | path_provider |
| UI | Material Design |

Dependency constraints are maintained in pubspec.yaml and the committed lockfile. Consult those files for the exact resolved versions.

## Repository layout

The application is organized around screens, services, state/providers, and models. Important paths referenced during development include:

- lib/screens/ — application screens.
- lib/services/tdlib_service.dart — Telegram/TDLib integration.
- lib/screens/bot_profile_screen.dart — bot profile interface.
- lib/theme.dart — application theme.
- android/ — Android-specific configuration.
- .github/workflows/ — CI and Android build automation.

Directory contents may change as development continues; inspect the repository for the current structure.

## Telegram setup

1. Create or configure a Telegram bot using [@BotFather](https://t.me/BotFather) and keep its bot token private.
2. Obtain a Telegram API ID and API Hash from [my.telegram.org](https://my.telegram.org).
3. Enter the required Telegram credentials in the application when prompted.
4. Complete the connection flow and verify that the expected bot profile is displayed.

**Security:** Never commit bot tokens, API hashes, session databases, signing keys, or other secrets to Git. Do not share screenshots or logs that expose credentials. If a token is exposed, revoke/regenerate it through BotFather.

## Development workflow

The established workflow uses **GitHub Codespaces for development** and **GitHub Actions for Android builds**. The active development branch is `dev`.

1. Open the repository in GitHub Codespaces.
2. Check out and update the development branch.
3. Install Flutter dependencies.
4. Make a focused change and run validation.
5. Commit and push to dev.
6. Review the GitHub Actions run and download its APK artifact.

Typical commands inside a configured Flutter environment:

\`\`\`bash
git checkout dev
git pull origin dev

flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test

git status
git add <files>
git commit -m "Describe the change"
git push origin dev
\`\`\`

Run the Android build when needed:

\`\`\`bash
flutter build apk --release
\`\`\`

Check .github/workflows/ for the exact configured triggers, SDK setup, artifact name, and retention period.

## Download a development APK

The existing development workflow is documented to build a release-mode APK and upload it as the tele-bot-gram-dev-apk artifact.

1. Open the repository's **Actions** tab.
2. Select the latest **Build Dev APK** run for the dev branch.
3. Find the tele-bot-gram-dev-apk artifact.
4. Download and extract the artifact ZIP.
5. Install app-release.apk on the Android device. Android may ask you to allow installation from that source.

The development APK is signed with a debug key according to the current workflow documentation. It is for development/testing, not production distribution. A private release keystore and secure signing process are required before publishing a production build. Never commit the keystore or passwords.

## Android background operation

The app can request an Android foreground service and display an ongoing notification while TDLib is connected. A foreground service can improve process priority, but it **does not guarantee uninterrupted 24/7 operation**.

Connectivity and execution can still be affected by:

- Android battery optimization and background execution limits.
- Manufacturer-specific task and power management.
- Device restarts, app updates, and force-stop actions.
- Mobile/Wi-Fi connectivity, NAT, and Telegram availability.

Test reconnection, process interruption, device restart, and battery-management behavior on the target device. Users may need to review Android battery settings for the app.

## Platform support

- **Android:** Primary development and runtime target.
- **Web:** Not currently documented as a supported deployment target. Web support requires a compatibility assessment, particularly for TDLib/native bindings, secure storage, and foreground-service functionality. A web interface may need a platform-specific Telegram client/service architecture rather than reusing Android-only code unchanged.

### Web-readiness checklist

- [ ] Audit dependencies and identify Android-only packages and APIs.
- [ ] Confirm whether the current TDLib integration can run in a browser; identify a supported web-compatible Telegram integration if not.
- [ ] Separate platform-independent UI/state logic from Android-specific services.
- [ ] Define secure authentication, token handling, and session persistence for browsers.
- [ ] Replace Android foreground-service assumptions with an appropriate web/backend runtime design.
- [ ] Add Flutter Web build and CI validation.
- [ ] Test responsive layouts and navigation at desktop, tablet, and mobile browser sizes.
- [ ] Document supported browsers, deployment, and operational limitations.

## Testing and release readiness

Before treating a build as stable, verify all of the following:

- [ ] Flutter analysis completes without errors.
- [ ] Automated Flutter tests pass.
- [ ] Android release APK builds successfully in GitHub Actions.
- [ ] APK installs and launches on a physical Android device.
- [ ] Telegram connection and session recovery work.
- [ ] Bot profile retrieval and command management work.
- [ ] Foreground notification and reconnection behavior are tested.
- [ ] Sensitive credentials are not present in logs, source control, or build artifacts.

## Contributing and change guidelines

- Inspect the existing implementation and current Git state before changing code.
- Verify TDLib model names and APIs against the installed dependency version; do not guess generated types.
- Fix root causes rather than suppressing analyzer diagnostics.
- Preserve working functionality and keep changes focused.
- Run formatting, analysis, tests, and an Android build after meaningful changes.
- Report actual validation results; do not mark untested behavior as complete.

## Project context

See [context.md](context.md) for the longer development handover: architecture notes, previous implementation history, the last recorded checkpoint, known issues, and the development roadmap.

---

**License:** No license is specified in this repository yet. All rights reserved unless and until a license is added.
