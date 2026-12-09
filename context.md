# Tele Bot Gram — Project Context

_Last consolidated: 2026-12-09_

## 1. Project identity

- **Project:** Tele Bot Gram
- **Repository:** `thefredyjacob/tele-bot-gram`
- **Active branch:** `dev`
- **Codespace workspace:** `/workspaces/tele-bot-gram`
- **Application:** Flutter-based Android application for managing Telegram bots.
- **Architecture goal:** Develop and build in GitHub Codespaces/GitHub Actions; install the generated APK on Android, where the intended bot runtime/backend responsibilities will operate.

This document consolidates the project context available from prior development conversations. It is not a substitute for inspecting the current source tree or verifying the latest build.

## 2. Product goals

The application is intended to provide a dedicated mobile console for Telegram bot administration, including:

- Telegram authentication and session handling.
- A central dashboard.
- Bot profile retrieval and management.
- Bot command retrieval, editing, and saving.
- Bot activity/status monitoring.
- Application and bot settings.
- Persistent Android foreground/background execution.
- Secure storage of credentials and session-related data.

## 3. Development and build workflow

The established workflow is:

1. Develop in GitHub Codespaces.
2. Work on the `dev` branch.
3. Commit and push changes to `origin/dev`.
4. Use GitHub Actions for Flutter validation and Android APK generation.
5. Download/install the generated APK on an Android device for runtime testing.

The user does not intend to rely on a local Windows Android build environment. Preserve the cloud-based development/build workflow.

Typical Git sequence previously used:

```bash
git checkout dev
git pull origin dev
# make and validate changes
git add <files>
git commit -m "Describe the change"
git push origin dev
```

Always inspect `git status` and the current branch before committing. Do not overwrite unrelated changes.

## 4. Technology stack recorded in prior discussion

These versions were recorded previously and must be checked against the current lockfile/configuration before changing dependencies:

| Component | Recorded version |
|---|---|
| Flutter | 3.50.2 |
| Dart | 3.14.2 |
| TDLib package | `tdlib ^1.8.71+1` |
| Riverpod | 3.5.0 |
| GoRouter | 18.2.0 |
| Secure storage | `secure_storage 11.2.0` |
| Path provider | 2.1.6 |
| Foreground task | 11.0.3 |
| Kotlin | 2.2.20 |
| Android Gradle Plugin | 9.1.1 |
| Gradle | 9.3.1 |

Do not assume these are the versions currently installed. The dependency lockfile and Android build files are authoritative.

## 5. Application areas identified

The previous discussions referenced these application modules:

- Authentication
- Dashboard
- Bot profile
- Bot commands
- Activity monitoring
- Settings
- Navigation
- Providers/state management
- Data models
- TDLib integration service
- Android foreground service

Paths explicitly mentioned include:

- `lib/screens/bot_profile_screen.dart`
- `lib/services/tdlib_service.dart`
- `lib/theme.dart`

Other filenames and directory names in earlier summaries were illustrative; inspect the repository before assuming they exist.

## 6. Previously reported implementation work

The previous development session reported work on:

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

The previous session reported that analysis and tests had passed at an earlier checkpoint and that APK build work was still in progress. These results must be revalidated; do not treat them as the current state.

## 7. Last recorded Git checkpoint

- **Branch:** `dev`
- **Commit:** `65c789eedc92749bbe28dffcb557dbf03ad15934`

This is the last checkpoint identified in the prior conversation. Verify the current remote branch head before basing changes on it.

## 8. Current known blocker

The latest reported analyzer/build issue is in:

- **File:** `lib/screens/bot_profile_screen.dart`
- **Location:** line 40, column 35
- **Diagnostic:** `type_test_with_undefined_name`

Reported message:

```text
The name 'UserTypeBot' isn't defined, so it can't be used in an 'is' expression.
The name 'UserTypeBot' isn't a type.
```

### Required investigation

1. Inspect the current `bot_profile_screen.dart` around line 40.
2. Inspect the installed TDLib package's generated model definitions and exports.
3. Determine the actual representation of a bot user in the installed package version.
4. Replace the invalid type reference with the real supported model/type check and correct property access.
5. Search the entire repository for other invalid or outdated TDLib type references.
6. Run formatting, static analysis, tests, and Android compilation.
7. Fix subsequent errors until a successful APK build is produced.

Do not invent a `UserTypeBot` class, assume a model name, or suppress the diagnostic without confirming the actual dependency API.

## 9. Engineering rules

- Inspect existing code before editing it.
- Fix root causes rather than hiding diagnostics.
- Verify APIs against the installed dependency version and generated source.
- Preserve existing working features and navigation.
- Avoid unnecessary dependencies, abstractions, and broad rewrites.
- Keep UI, providers, models, and service responsibilities appropriately separated.
- Check all affected call sites when changing a model or service interface.
- Run validation after meaningful changes.
- Report actual command results; never claim a build or test passed without running it.
- Keep commits focused and meaningful on `dev`.
- Do not force-push or discard user changes.

## 10. Immediate roadmap

| Priority | Task | State from last conversation |
|---|---|---|
| P0 | Resolve `UserTypeBot` type error | Pending |
| P0 | Find remaining compile/analyzer errors | Revalidate |
| P0 | Run Flutter formatting and static analysis | Revalidate |
| P0 | Run automated tests | Revalidate |
| P0 | Generate a working Android APK | Pending/revalidate |
| P1 | Runtime-test Telegram authentication/session | Previously implemented; verify |
| P1 | Runtime-test bot profile operations | Previously implemented; verify |
| P1 | Runtime-test command management | Previously implemented; verify |
| P1 | Runtime-test foreground execution | Previously implemented; verify |
| P2 | Validate activity monitoring | Pending |
| P2 | Test Android background reliability/recovery | Pending |
| P2 | End-to-end application testing | Pending |

## 11. Definition of done for the current milestone

The current milestone is complete only when:

- Flutter analysis has no unresolved errors.
- Automated tests pass.
- Android compilation produces the APK successfully through the cloud workflow.
- The APK installs and launches on Android.
- Telegram authentication/session behavior is tested.
- Bot profile data is retrieved and displayed correctly.
- Bot command management works.
- Foreground/background behavior is tested under realistic interruption/restart conditions.

## 12. How to resume

Start by checking the current repository state and branch, then inspect `lib/screens/bot_profile_screen.dart` and the installed TDLib generated types. Resolve the `UserTypeBot` issue based on the actual package API, search for related type mismatches, and continue through the full validation/build sequence.

**Do not assume the previous session's reported fixes or build status are still current.**
