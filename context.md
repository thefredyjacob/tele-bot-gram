# Tele Bot Gram — Project Context

_Last reviewed and updated: 2026-12-09_

> This is the project handover and working source of truth for future development conversations. It distinguishes repository facts verified during the latest review from earlier implementation reports and items that still require validation.

## 1. Project identity

- **Project:** Tele Bot Gram
- **Repository:** **thefredyjacob/tele-bot-gram**
- **Development branch:** **dev**
- **Codespaces workspace previously used:** /workspaces/tele-bot-gram
- **Application:** Flutter application for managing Telegram bots, with Android as the primary development/runtime target.
- **Telegram integration:** TDLib through the Dart tdlib package.
- **Development/build model:** Develop in GitHub Codespaces and use GitHub Actions for cloud validation and Android APK builds. Install generated APKs on Android for runtime testing.

The project is actively evolving. Do not assume that a feature described as implemented has passed current end-to-end testing.

## 2. Product goals and intended capabilities

The application is intended to provide a mobile console for Telegram bot administration:

- Telegram connection, authentication, and session handling.
- A central bot dashboard.
- Bot profile retrieval and management.
- Bot command retrieval, editing, and saving.
- Bot activity and status monitoring.
- Application and bot settings.
- Android foreground/background operation while TDLib is active.
- Secure local storage for sensitive configuration and session-related data.

The exact feature set available in any build must be confirmed against the current source and tested application.

## 3. Current repository and documentation status

The following repository facts were checked against the dev branch during this review:

- README.md exists and was rewritten with project overview, stack, Telegram setup/security, cloud development workflow, APK artifact instructions, Android background limitations, a Flutter Web readiness checklist, testing guidance, and a link to this file.
- The README rewrite was committed successfully with message: **docs: rewrite project README**.
- **README commit returned by GitHub:** 169b00b29239d6126da7928da3bf909d8248b387.
- pubspec.yaml and pubspec.lock were inspected.
- lib/screens/bot_profile_screen.dart was inspected and still contains the invalid td_api.UserTypeBot type reference described below.
- The earlier checkpoint 65c789eedc92749bbe28dffcb557dbf03ad15934 is no longer the correct documentation checkpoint. Use the README commit above as the latest confirmed documentation commit, but do not assume it is the current branch HEAD without checking GitHub.

Repository links:

- [Repository](https://github.com/thefredyjacob/tele-bot-gram)
- [Development branch](https://github.com/thefredyjacob/tele-bot-gram/tree/dev)
- [README](https://github.com/thefredyjacob/tele-bot-gram/blob/dev/README.md)
- [This context file](https://github.com/thefredyjacob/tele-bot-gram/blob/dev/context.md)

## 4. Technology and dependency baseline

### Declared direct dependencies in pubspec.yaml

| Package / component | Declared constraint |
|---|---|
| Flutter SDK | SDK dependency |
| Dart SDK | ^3.14.2 |
| tdlib | ^1.8.71+1 |
| flutter_riverpod | ^3.5.0 |
| go_router | ^18.2.0 |
| flutter_secure_storage | ^11.2.0 |
| flutter_foreground_task | ^11.0.3 |
| path_provider | ^2.1.6 |
| material_ui | ^1.1.0 |
| cupertino_icons | ^1.0.8 |
| flutter_lints | ^6.0.0 (development) |

### Resolved versions observed in pubspec.lock

| Package | Locked version |
|---|---:|
| tdlib | 1.8.71+1 |
| flutter_riverpod | 3.5.0 |
| go_router | 18.2.0 |
| flutter_secure_storage | 11.2.0 |
| flutter_foreground_task | 11.0.3 |
| path_provider | 2.1.6 |
| material_ui | 1.13.0 |
| cupertino_icons | 1.0.9 |
| flutter_lints | 6.0.0 |

The lockfile records Dart SDK compatibility as >=3.14.2 <4.0.0 and Flutter as >=3.47.0. A previous development note recorded Flutter 3.50.2 and Dart 3.14.2; verify the actual Codespaces/Actions toolchain before relying on those exact installed versions.

Earlier notes also recorded Kotlin 2.2.20, Android Gradle Plugin 9.1.1, and Gradle 9.3.1. These Android build-tool versions have not been independently rechecked in this review; inspect the current Android Gradle files and wrapper before modifying them.

**Correction to earlier context:** The secure-storage package is flutter_secure_storage, not secure_storage.

## 5. Application areas and known paths

Application areas identified during development:

- Authentication and Telegram session handling.
- Dashboard.
- Bot profile.
- Bot commands.
- Activity/status monitoring.
- Settings.
- Navigation.
- Riverpod providers/state management.
- Data models.
- TDLib service.
- Android foreground service.

Paths explicitly encountered:

- lib/screens/bot_profile_screen.dart
- lib/services/tdlib_service.dart
- lib/theme.dart
- pubspec.yaml
- pubspec.lock
- README.md
- context.md

Do not assume other filenames or directory structures from earlier summaries; inspect the repository before editing.

## 6. Implementation history (reported by previous development sessions)

Previous sessions reported work on:

- Theme and navigation corrections.
- TDLib service implementation/restructuring.
- Telegram authentication and session handling.
- Session recovery and logout handling.
- Bot profile retrieval/editing.
- Telegram bot command retrieval, editing, and saving.
- Foreground service controls.
- Android Kotlin/Gradle configuration.
- GitHub Actions Android SDK/build workflow.
- Flutter analysis/test workflow.
- APK generation workflow and README documentation.

These are implementation-history notes, not a statement that every feature is currently working. Revalidate all behavior and build status before declaring it complete.

## 7. Current confirmed code issue: UserTypeBot

### Repository inspection result

The current dev version of lib/screens/bot_profile_screen.dart still contains this logic:

~~~dart
final canEdit = bot.type is td_api.UserTypeBot &&
    (bot.type as td_api.UserTypeBot).canBeEdited;
~~~

The file imports package:tdlib/td_api.dart as td_api. The referenced UserTypeBot symbol is the same undefined type reported by the analyzer in the previous conversation.

Reported diagnostic:

~~~text
The name 'UserTypeBot' isn't defined, so it can't be used in an 'is' expression.
The name 'UserTypeBot' isn't a type.
Diagnostic: type_test_with_undefined_name
Location previously reported: lib/screens/bot_profile_screen.dart:40:35
~~~

**Status: confirmed still present in the inspected dev source. It has not been fixed by the README/context documentation commits.**

### Required fix procedure

1. Inspect the current bot_profile_screen.dart and all related TDLib service/model usage.
2. Inspect the generated TDLib model source and exports for the exact locked package version tdlib 1.8.71+1.
3. Identify the actual TDLib representation of the bot user type and its editable capability.
4. Replace the invalid type test/cast with the real supported generated model API.
5. Search the entire repository for related invalid or outdated TDLib type names and property accesses.
6. Run Dart formatting, flutter analyze, flutter test, and an Android release build.
7. Fix subsequent errors based on actual compiler/analyzer output until the build succeeds.

Do not create an arbitrary UserTypeBot class, guess a generated class name, or silence the diagnostic without verifying the installed package API.

## 8. Development, CI, and APK workflow

The established working approach is cloud-based:

1. Open the repository in GitHub Codespaces.
2. Check the active branch and working tree.
3. Update dev from origin.
4. Run flutter pub get.
5. Make focused changes.
6. Run formatter, analyzer, and tests.
7. Build through the configured GitHub Actions workflow (or use Flutter build in a configured Codespace if appropriate).
8. Inspect the workflow result and retrieve the APK artifact.
9. Install and test the APK on Android.

Typical commands:

~~~bash
git checkout dev
git pull origin dev
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
git status
~~~

Android build command in a configured Flutter environment:

~~~bash
flutter build apk --release
~~~

The current README documents the workflow as **Build Dev APK**, with an artifact named tele-bot-gram-dev-apk containing app-release.apk. The README also records that this development APK is signed with a debug key and is not a production-distribution build. These workflow details should be checked against the actual .github/workflows/ files and latest Actions run before relying on them.

Never commit signing keys, passwords, Telegram tokens, API hashes, session databases, or other secrets. Do not force-push or discard unrelated user changes. Inspect git status before staging.

## 9. GitHub Release and APK requests

The user previously requested:

- A release APK built from the dev branch.
- A formal GitHub Release.
- Validation and correction of the latest build.

The available records do not establish that a formal GitHub Release was successfully published or that a final working APK was delivered. Treat these as outstanding verification/delivery tasks until the Releases page and Actions artifacts confirm otherwise.

A debug-signed development APK must not be described as a production-signed release. Before a production release, establish a secure release-keystore/signing workflow using GitHub secrets or an equivalent protected mechanism.

## 10. Flutter Web accessibility

The user asked whether the Flutter application can be accessible on the web and requested a todo list. The new README includes a web-readiness checklist.

Web is **not yet confirmed as a supported deployment target**. Do not claim that the app currently builds or works on Web.

Outstanding assessment/work:

- Audit dependencies and identify Android-only packages and native TDLib bindings.
- Determine whether the existing TDLib integration can run in a browser. If not, choose a suitable web-compatible client or backend service architecture.
- Separate shared UI/state/business logic from Android-only services.
- Design secure browser authentication, token handling, and session persistence.
- Replace Android foreground-service assumptions with a web/backend runtime design.
- Add Flutter Web build and CI validation.
- Test responsive layouts/navigation on desktop, tablet, and mobile browsers.
- Document supported browsers, deployment, and runtime limitations.

A browser UI may require a server-side Telegram/TDLib component rather than running the current Android-native integration directly in the browser.

## 11. Engineering rules

- Inspect current source and Git state before making changes.
- Fix root causes rather than suppressing diagnostics.
- Verify generated TDLib types and APIs against the installed/locked dependency version.
- Preserve working features and navigation; avoid unnecessary broad rewrites.
- Keep UI, providers, models, and services appropriately separated.
- Check all affected call sites when changing a model or service interface.
- Run formatting, static analysis, tests, and build validation after meaningful changes.
- Report actual command outputs; never claim tests/builds passed unless executed.
- Keep commits focused and meaningful on dev.
- Do not force-push or overwrite unrelated changes.
- Distinguish implemented, build-verified, and device-tested features.

## 12. Current roadmap

| Priority | Task | Current status |
|---|---|---|
| P0 | Fix td_api.UserTypeBot in bot profile screen using the actual TDLib API | Confirmed present in current inspected dev source |
| P0 | Search for related TDLib type/API mismatches | Pending |
| P0 | Run formatter and Flutter static analysis | Must revalidate after fix |
| P0 | Run automated Flutter tests | Must revalidate |
| P0 | Produce a successful Android APK from dev | Not confirmed complete |
| P0 | Verify latest GitHub Actions run and APK artifact | Pending |
| P1 | Verify Telegram authentication and session recovery on device | Previously implemented; runtime test required |
| P1 | Verify bot profile retrieval/editing | Previously implemented; runtime test required |
| P1 | Verify command management | Previously implemented; runtime test required |
| P1 | Verify foreground notification, reconnection, and interruption handling | Previously implemented; runtime test required |
| P1 | Confirm whether a formal GitHub Release exists; publish when build/signing requirements are met | Not confirmed |
| P2 | Complete activity-monitoring validation | Pending |
| P2 | Test Android background reliability and restart recovery | Pending |
| P2 | Complete end-to-end Android testing | Pending |
| P2 | Work through Flutter Web readiness checklist | Planned / not implemented |

## 13. Definition of done for the current Android milestone

The milestone is complete only when:

- Flutter analysis has no unresolved errors.
- Automated tests pass.
- GitHub Actions produces the Android APK successfully.
- The APK installs and launches on a physical Android device.
- Telegram authentication and session recovery are tested.
- Bot profile data is retrieved and displayed correctly.
- Bot command management works.
- Foreground/background behavior is tested under realistic interruptions and restarts.
- Secrets are not exposed in source control, logs, or artifacts.

A formal production release additionally requires a verified production signing process and a published GitHub Release with appropriate notes and artifacts.

## 14. How to resume

Start by checking the current dev branch HEAD and working tree. Then fix the still-present td_api.UserTypeBot reference by inspecting the generated TDLib API for the locked package. Search for related type mismatches, run formatter/analyzer/tests, and continue through Android APK build and device validation.

Keep this file updated whenever architecture, dependency versions, build workflow, known blockers, release status, or project decisions materially change.


## 15. Revised core product requirement — manage all user-owned bots

**Decision added 2026-12-10:** Tele Bot Gram must manage all Telegram bots owned by the authenticated user, not just one bot. This is a foundational requirement, not an optional enhancement or a bot-selector-only UI change.

### Required direction

- Authenticate the Telegram user account and discover owned bots using MTProto `bots.getAdminedBots` (Telegram documents this as a user-only method returning `Vector<User>`).
- Provide a central **My Bots** inventory, refresh, bot selection, and an isolated workspace for each bot.
- Keep profile, commands, configuration, activity, status, credentials, and preferences associated with a stable bot ID.
- Persist inventory and selection across restarts.
- Support manual registration when additional bot-token authorization is required.
- Preserve existing authentication/session handling, dashboard, profile and command management, activity monitoring, settings, navigation, TDLib service lifecycle, secure storage, notifications, and Android foreground/background execution.
- Continue supporting the existing single-bot workflow as a one-bot inventory.
- Removing a bot from the app must not delete or revoke the Telegram bot.

### Important API constraint

Telegram's documented MTProto `bots.getAdminedBots` method lists bots owned by the current user and is available to user accounts. The simplified HTTP Bot API does not offer general ownership enumeration. Discovery does not automatically prove that every bot token or every bot-specific operation is available; verify each authorization and operation boundary against the actual TDLib package before implementation.

### Required design and testing

Multi-bot identity must be explicit in models, providers, service operations, storage keys, and asynchronous events. Do not let a mutable selected-bot value cause cross-bot data leakage. Test discovery, refresh/reconciliation, switching, per-bot isolation, persistence, session expiry/recovery, and regression of all existing features.

The full requirements and acceptance checklist are maintained in [REQUIREMENTS.md](REQUIREMENTS.md). The README also summarizes this requirement.

