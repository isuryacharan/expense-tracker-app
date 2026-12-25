# Expense Tracker

A personal expense tracker for the owner's own Android phone. It reads transaction SMS on the
device, extracts the details, categorises spending and shows a dashboard. It is sideloaded: no
Play Store release, no iOS version, no backend, no login.

## Rules

- SMS content never leaves the phone: no network calls with user data, no analytics, no crash
  reporting. `android.allowBackup` stays `false`.
- Release builds have no `INTERNET` permission (`plugins/withOfflineRelease.js`). Keep it that way.
- Never log message bodies and never commit real messages. Test fixtures must be fake.
- The only SMS permissions are `READ_SMS` and `RECEIVE_SMS`. Never request `SEND_SMS`.
- Ignore OTP messages and never store them.
- Store money as integer paise, never floats.
- Keep parsing as pure TypeScript functions in `src/parsing`, separate from UI and native code.
- Never read the owner's SMS through adb, and never ask them to paste real messages.

## Stack

- Expo SDK 58, development build (not Expo Go), Expo Router, strict TypeScript
- `modules/sms-reader`: local Expo module in Kotlin
- From milestone 2: expo-sqlite with SQLCipher and Drizzle; encryption key in expo-secure-store
- Later: Victory Native for charts, react-native-fast-tflite for ML

Expo changes every release. Check the docs for the installed SDK before using an API
(https://docs.expo.dev/versions/v58.0.0/, or add `.md` to any docs URL). Install packages with
`npx expo install <package>`. ESLint stays on 9 until eslint-config-expo's plugins support 10.

`android/` is generated and git-ignored. Never edit it by hand: change `app.json`, a config plugin
or `modules/sms-reader`.

## Commands

| Command | Purpose |
|---|---|
| `npm run typecheck` | TypeScript check |
| `npm run lint` | ESLint, warnings fail |
| `npm test` | Jest unit tests |
| `npx expo run:android` | Build and install the development build, then start Metro |
| `npm start` | Start Metro only, when no native code changed |
| `npm run android:release` | Build and install the offline release build |
| `npx expo prebuild --clean -p android` | Regenerate `android/` after config changes |

Builds need JDK 17 and `ANDROID_HOME`.

## Roadmap

Work on one milestone at a time. Do not build ahead.

1. Read SMS and list transaction messages
2. Parse amount, debit/credit, merchant, account and date. Handle duplicates, refunds, failed
   payments and self-transfers. Give every transaction a `source` field (sms, notification, manual)
3. Quick manual entry for cash, then optional notification capture from UPI apps, de-duplicated
   against SMS
4. Categorise: the owner's past corrections, then rules, then ask
5. Dashboard: monthly total, category split, trend, top merchants; plus backup export
6. Small on-device ML model for unseen merchants
