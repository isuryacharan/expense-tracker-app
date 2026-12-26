# Expense Tracker

A personal expense tracker for the owner's own Android phone. It reads transaction SMS on the
device, extracts the details, categorises spending and shows a dashboard. It is sideloaded: no
Play Store release, no iOS version, no backend, no login.

## Rules

- SMS content never leaves the phone: no network calls with user data, no analytics, no crash
  reporting. `android.allowBackup` stays `false`.
- Release builds have no `INTERNET` permission. Only the debug and profile manifests declare it, for
  Flutter's tooling. Keep it that way.
- Never log message bodies and never commit real messages. Test fixtures must be fake.
- The only SMS permissions are `READ_SMS` and `RECEIVE_SMS`. Never request `SEND_SMS`.
  The others are for notifications: showing them, exact alarms and restarts
- Ignore OTP messages and never store them.
- Never store message text. The database keeps a link to the SMS, and the details screen reads it from
  the inbox.
- Store money as integer paise, never floats.
- Keep parsing as pure Dart functions in `lib/parsing`, separate from UI and native code. Raise
  `parserVersion` when parsing changes, so saved messages are parsed again.
- Never block the UI isolate: work that grows with the number of messages runs in another isolate
  or is cached per merchant.
- Never read the owner's SMS through adb, and never ask them to paste real messages.

## Stack

- Flutter stable, Android only, Dart with strict analysis
- SMS access: Kotlin in the app's `android/` folder, over a MethodChannel and an EventChannel.
  The pub.dev SMS packages were checked and rejected: they read on the main thread, log message text
  or corrupt long messages
- permission_handler for the SMS and notification permissions
- Notifications: Kotlin receivers and alarms start `backgroundMain` in `lib/main.dart` without a screen, or
  ask the open app (`SpendingUpdate.kt`). Both use the same code as Overview, so the numbers match
- The home screen widget (`TodayWidget.kt`) shows pictures drawn in Kotlin, because widgets can't use the app's
  fonts or shader. The launcher lays them out, so a new size must never need the app. `GlassBubble.kt` repeats the light of `shaders/bubble.frag`; keep them alike
- `tool/icon/draw.py` draws the app and notification icons
- Drift on SQLite3MultipleCiphers (set under `hooks` in `pubspec.yaml`), which replaced SQLCipher in
  Drift's docs. The key is in flutter_secure_storage
- Charts are plain widgets, so there is no chart package
- The look is our own, in `lib/ui`: glass panels, bubbles, sheets, pages and text styles. Material
  is only the plumbing (routes, text fields), so don't use its visible widgets or `Icons`. The
  approved design is `design/prototype/index.html`
- Bubbles are drawn by `shaders/bubble.frag` and moved by `lib/ui/bubble_field.dart`. The movement
  must come to rest, to save battery
- Motion uses the springs in `lib/ui/springs.dart`. They pass their end, so don't use them for opacity
- Inter Tight (OFL) and Phosphor icons (MIT) are bundled in `assets/fonts`. A new icon only needs its
  code point in `lib/ui/app_icons.dart`
- Category model: MiniLM (Apache-2.0, frozen) run by flutter_onnxruntime, plus a small layer in Dart
  (`lib/categories`) that learns from the owner's choices. `tool/category_model/train.py` makes the
  files in `assets/category_model`. Run it again after changing `names.txt` or the `Category` enum
- `android/key.properties` (never committed) points to the release key. Without it, release builds use the
  debug key and can't update an installed release. Raise the version in `pubspec.yaml` for each release

Check the current Flutter and package docs before using an API. Add packages with
`flutter pub add <package>`, and only when a milestone needs them.

## Commands

| Command | Purpose |
|---|---|
| `flutter analyze` | Type checks and lints |
| `dart run build_runner build` | Regenerate Drift code after a table change |
| `flutter test` | Unit and widget tests |
| `flutter run` | Build, install and run the debug build |
| `flutter run --release` | Build and install the offline release build |
| `flutter run -t tool/demo/main.dart` | On an emulator: a few months of made-up payments, for screenshots |
| `flutter run --release -t tool/perf/main.dart` | On an emulator: 6,000 made-up messages, logging every stall over 16 ms |

## Roadmap

Work on one milestone at a time. Do not build ahead.

1. Read SMS and list transaction messages
2. Parse amount, debit/credit, merchant, account and date. Handle duplicates, refunds, failed
   payments and self-transfers. Give every transaction a `source` field (sms, notification, manual)
3. Quick manual entry for cash, then optional notification capture from UPI apps, de-duplicated
   against SMS
4. Categorise: the owner's past corrections, then rules, then the model when it is sure, then ask
5. Dashboard: monthly total, category split, trend, top merchants. The owner decided against
   backup and restore
6. Small on-device ML model for unseen merchants. It only sees the merchant's name
7. Accounts: found in the messages by bank and last digits (`lib/parsing/accounts.dart`), with the
   last reported balance adjusted by later payments. The owner can rename, retype, merge and hide
