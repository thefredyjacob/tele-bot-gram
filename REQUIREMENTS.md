# Tele Bot Gram — Product Requirements

_Last updated: 2026-12-10_

## 1. Product direction

Tele Bot Gram is a Flutter-based Telegram bot administration console. Its core purpose is to let one authenticated Telegram user manage **all Telegram bots owned by that user** from one application.

The application must not be architected around a single bot. Multi-bot support is foundational and must be reflected in persistence, models, services, state management, navigation, UI, background execution, and automated tests.

This document defines intended requirements. It does not imply that a feature is already implemented or verified.

## 2. Core user journey

1. The user authenticates their Telegram user account.
2. The app discovers bots owned by that account.
3. The app displays the complete discovered inventory in **My Bots**.
4. The user selects any bot and enters its dedicated management workspace.
5. The user manages supported profile/details, commands, configuration, activity, and status for that bot.
6. The app retains the inventory and selection across restarts and can refresh ownership data from Telegram.

## 3. P0 — Multi-bot inventory and management

### 3.1 Ownership discovery

- Use the user-authorized Telegram MTProto method `bots.getAdminedBots` to retrieve bots owned by the current user.
- The method is documented by Telegram as returning a `Vector<User>` and being available to users.
- Map returned Telegram user records into an application-owned bot model using verified generated TDLib types.
- Capture available identity information, including Telegram user ID, username, display name, and bot status.
- Handle empty results, loading, refresh, API errors, partial data, session expiry, and bots no longer returned by Telegram.
- Reconcile refreshed results with the local inventory without silently losing user-specific local preferences.

### 3.2 Central bot inventory

- Provide a dedicated **My Bots** screen listing all discovered and manually registered bots.
- Provide refresh and clear discovery/connection states.
- Allow selection of a bot and navigation to its management workspace.
- Support search/filtering when the inventory grows.
- Allow a manually added bot where additional token-based access is required or a bot cannot be discovered through the account session.
- Distinguish Telegram-discovered bots from manually registered bots.
- Allow removal from the app inventory. Removal must not imply deletion or revocation on Telegram.

### 3.3 Per-bot management workspace

Each bot must have isolated state and a dedicated workspace containing:

- **Overview:** identity, current selection, connection/authorization state, and summary.
- **Profile:** retrieve and edit bot profile details where supported by Telegram and the active authorization.
- **Commands:** retrieve, edit, and save commands for the selected bot, preserving existing command-management behavior.
- **Activity:** bot-specific activity and monitoring data.
- **Configuration:** bot-specific settings and connection details.
- **Status:** per-bot health, last refresh, errors, and monitoring state.

Not every Telegram operation is necessarily available through every authorization method. Confirm API permissions and token requirements for each operation before implementing it.

### 3.4 Account-wide dashboard

- Show aggregate counts and status for the user's bot inventory.
- Provide a quick path to each bot.
- Surface account-level Telegram session state separately from each bot's operational/authorization state.
- Do not combine or misattribute one bot's activity, errors, commands, or configuration with another bot.

## 4. P0 — Preserve existing application functionality

Multi-bot support extends the existing application. It must not remove, regress, or silently simplify:

- Telegram authentication and session handling.
- Existing dashboard capabilities.
- Bot profile retrieval and editing.
- Command retrieval, editing, and saving.
- Activity and status monitoring.
- Application and bot settings.
- Existing navigation and screen behavior.
- TDLib integration and service lifecycle.
- Secure local storage.
- Android foreground service and background execution.
- Notifications, reconnect handling, and session recovery.

Existing single-bot workflows must continue to work as a one-item inventory.

## 5. P1 — Persistence, background operation, and notifications

- Persist the bot inventory and selected bot across application restarts.
- Persist per-bot preferences independently.
- Store sensitive tokens and session data only in secure storage.
- Maintain bot identity boundaries in background services and event processing.
- Associate notifications and errors with the correct bot.
- Support reconnect/recovery without duplicating bot registrations or mixing bot sessions.
- Clearly indicate when a bot's monitoring is paused, disconnected, unauthorized, or unavailable.
- Respect Android foreground-service and battery-management constraints; do not promise guaranteed 24/7 execution.

## 6. P1 — Security and authorization

- Authenticate the Telegram user account for ownership discovery.
- Never expose API hashes, bot tokens, or session databases in UI diagnostics, logs, crash reports, source control, or build artifacts.
- Do not assume that an owned-bot list automatically supplies bot tokens.
- Use explicit token entry/authorization only when the selected integration requires it.
- Keep each bot's credentials isolated and securely stored.
- Removing an item from My Bots must only remove the app's local registration unless a separate Telegram-side action is explicitly implemented and confirmed.
- Do not perform destructive actions on Telegram as a side effect of local inventory management.

## 7. Telegram API and integration constraints

Telegram documents `bots.getAdminedBots` as “Get a list of bots owned by the current user”; it has no parameters, returns `Vector<User>`, and is restricted to user accounts. This is the intended discovery operation.

The simplified HTTP Bot API does not provide a general endpoint for enumerating all bots owned by a user. Do not attempt to satisfy ownership discovery by calling Bot API methods with one bot token.

Before implementation:

1. Verify whether the locked `tdlib` Dart package exposes `bots.getAdminedBots` and its generated request/result/user types.
2. Verify the actual TDLib authorization context and whether the method can be invoked from the current client/service.
3. Verify which per-bot profile and command operations are supported for an authenticated user versus a bot-token session.
4. Determine whether discovered bot identifiers can be used directly for each operation or whether an additional bot token/session is required.
5. If the current package does not expose the method, evaluate a compatible MTProto implementation or a carefully isolated integration layer. Do not invent TDLib generated classes or silently substitute a different API with weaker semantics.

Official references:
- [Telegram MTProto: bots.getAdminedBots](https://core.telegram.org/method/bots.getAdminedBots)
- [Telegram MTProto methods](https://core.telegram.org/methods)
- [Telegram Bot API](https://core.telegram.org/bots/api)

## 8. P2 — UX and scalability

- Make My Bots usable with a small or large inventory.
- Show bot name and username consistently, with a stable identifier available in details.
- Clearly distinguish the selected bot in navigation and management screens.
- Provide useful empty, loading, error, offline, and unauthorized states.
- Use responsive layouts and accessible labels.
- Preserve a coherent mobile-first experience while keeping Flutter Web readiness as a separate platform workstream.

## 9. Navigation direction

Recommended information architecture:

1. Dashboard — account-wide overview.
2. My Bots — all discovered and manually registered bots.
3. Selected bot workspace:
   - Overview
   - Profile
   - Commands
   - Activity
   - Configuration
4. Notifications — account-wide and bot-specific alerts.
5. Settings — app-wide preferences and Telegram account/session controls.

This is the intended navigation direction; inspect the current router and screens before changing implementation.

## 10. Acceptance criteria

### Multi-bot behavior

- [ ] User can authenticate their Telegram user account.
- [ ] App invokes the supported ownership-discovery method and retrieves all bots returned for that account.
- [ ] Every returned bot is displayed in My Bots with available identity details.
- [ ] User can refresh the inventory and see clear loading, empty, and error states.
- [ ] User can select and switch between bots without signing out.
- [ ] Each bot opens the correct dedicated management workspace.
- [ ] Commands, profile/configuration, activity, and status remain associated with the correct bot.
- [ ] Editing one bot does not modify another bot's state.
- [ ] Inventory, selected bot, and local preferences persist across app restarts.
- [ ] Manual registration is available when supported discovery or authorization is insufficient.
- [ ] Removing a local registration does not delete the Telegram bot.

### Regression protection

- [ ] Existing authentication and session recovery continue to work.
- [ ] Existing dashboard functionality is retained.
- [ ] Existing bot profile functionality is retained.
- [ ] Existing command management is retained.
- [ ] Existing activity/status monitoring is retained.
- [ ] Existing settings and navigation are retained.
- [ ] TDLib service lifecycle and foreground/background execution are retained.
- [ ] Notifications and reconnect handling remain correct.
- [ ] Single-bot usage remains supported.

### Quality and validation

- [ ] Unit tests cover ownership response mapping and malformed/partial records.
- [ ] Tests cover persistence, refresh/reconciliation, bot switching, and per-bot state isolation.
- [ ] Tests cover empty inventory, authorization failure, session expiry, and recovery.
- [ ] Flutter formatting and static analysis pass.
- [ ] Automated tests pass.
- [ ] Android release APK builds through GitHub Actions.
- [ ] Device tests verify authentication, multiple bot selection, command/profile isolation, restart persistence, notifications, and background recovery.

## 11. Priorities

| Priority | Requirement |
|---|---|
| P0 | User-account bot ownership discovery |
| P0 | Multi-bot inventory and persistent bot registry |
| P0 | Bot selection and isolated per-bot workspace |
| P0 | Preserve all existing features and single-bot workflows |
| P0 | Verify MTProto/TDLib API support and authorization boundaries |
| P1 | Per-bot persistence, monitoring, background execution, and notifications |
| P1 | Secure per-bot credential handling and recovery |
| P2 | Inventory search/filtering and UX refinements |
| P2 | Flutter Web compatibility assessment and implementation |

## 12. Engineering rules

- Inspect the current implementation and Git state before editing.
- Verify generated TDLib types and methods against the locked dependency version.
- Fix root causes; do not suppress compiler/analyzer errors to make a build appear green.
- Keep bot identity and state explicit in models, providers, service calls, storage keys, and event handling.
- Avoid global mutable “current bot” state leaking into asynchronous work; bind operations/events to a stable bot identifier.
- Preserve existing functionality and keep changes focused.
- Run formatting, analysis, tests, and Android build validation after meaningful changes.
- Report actual results; distinguish planned, implemented, build-verified, and device-tested behavior.
- Work on `dev` through GitHub Codespaces/GitHub Actions and do not force-push.

---
