# Expense Tracker: private, offline SMS expense tracker for Android

**A free, open-source expense tracker for India that reads your bank and UPI transaction SMS on your phone, sorts your spending automatically and never goes online.**

[![Licence: MIT](https://img.shields.io/badge/licence-MIT-blue.svg)](LICENSE)
![Platform: Android 7+](https://img.shields.io/badge/Android-7%2B-3DDC84?logo=android&logoColor=white)
![Built with Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![No internet permission](https://img.shields.io/badge/internet%20permission-none-success)

Your bank already sends you a message for every payment. This app turns those messages into a clear picture of where your money goes, with no account, no ads, no tracking and no server. The release build doesn't even have Android's internet permission.

<p align="center">
  <img src="docs/screenshots/overview.webp" width="24%" alt="Monthly spending overview with a glass bubble for each category">
  <img src="docs/screenshots/category.webp" width="24%" alt="Food and dining payments for the month">
  <img src="docs/screenshots/activity.webp" width="24%" alt="List of transactions read from bank SMS, with categories">
  <img src="docs/screenshots/overview-dark.webp" width="24%" alt="Monthly spending overview in dark mode">
</p>

<p align="center"><sub>All names and amounts in the screenshots are made up.</sub></p>

## Features

- **Automatic expense tracking from SMS.** Finds the amount, merchant, account and date in debit, credit, UPI and card messages.
- **Automatic categories.** Your own past choices come first, then built-in rules, then a small machine-learning model that runs on the phone. It learns from your corrections and asks when it isn't sure.
- **Monthly overview.** Total spending, a floating bubble for each category, a six-month trend and top merchants.
- **Bank accounts and credit cards.** Found from your messages, with estimated balances. Filter by account, rename, merge or hide them.
- **Duplicates and transfers handled.** Recognises repeated messages, refunds, failed payments and transfers between your own accounts, so they don't inflate your spending.
- **Home screen widget.** Today's spending at a glance, updated with each payment.
- **Notifications.** An optional fixed notification with today's total, and a daily spending report.
- **Cash entries.** Add what you paid in cash by hand.
- **Light and dark mode**, with physics-driven glass bubbles you can throw around.

<p align="center">
  <img src="android/app/src/main/res/drawable-nodpi/today_widget_preview.png" width="170" alt="Home screen widget with today's spending, light">
  &nbsp;&nbsp;
  <img src="android/app/src/main/res/drawable-night-nodpi/today_widget_preview.png" width="170" alt="Home screen widget with today's spending, dark">
</p>

## Privacy

An app that reads your SMS should have to prove itself. You can check each of these in the code:

- **No internet access.** The release build doesn't request the `INTERNET` permission, so Android itself blocks it from sending anything. Only debug and profile builds have it, for Flutter's tools.
- **Read-only SMS access.** It asks for `READ_SMS` and `RECEIVE_SMS`, and never for `SEND_SMS`.
- **OTPs are ignored** and never stored.
- **Message text is never stored.** The database only keeps a link to the message in your inbox.
- **Encrypted database**, with its key protected by Android's keystore. Android backup is turned off.
- **No analytics, crash reporting or ads.**

Amounts are visible on your home screen or lock screen if you turn on the widget or notifications.

## Supported banks

Built for English transaction messages in Indian rupees. It recognises the names of more than 30 banks, cards and wallets, including HDFC Bank, ICICI Bank, SBI, Axis Bank, Kotak, Punjab National Bank, Bank of Baroda, Canara Bank, IDFC FIRST Bank, IndusInd Bank, Yes Bank, Paytm, PhonePe, Google Pay and Amazon Pay.

Messages from other banks can work too, since parsing depends on the wording rather than the sender. Banks change their wording, so check the totals before relying on them.

## Install

1. On your phone, download the APK from the [latest release](https://github.com/isuryacharan/expense-tracker-app/releases/latest).
2. Open it, and allow your browser to install apps if Android asks.
3. Open Expense Tracker and allow SMS access.

It needs a 64-bit ARM phone with Android 7 or newer, which covers most current phones. It isn't on Google Play, so Android or Play Protect may warn you about it. If Android blocks the SMS permission, open the app's page in Android's settings, tap the menu in the corner and choose **Allow restricted settings**.

The app can't check for updates because it has no internet access. To hear about new versions, choose **Watch → Custom → Releases** on this page.

### Build it yourself

You need [Flutter](https://docs.flutter.dev/get-started/install) (stable, with Dart 3.14.4 or newer) and the Android SDK.

```sh
git clone https://github.com/isuryacharan/expense-tracker-app.git
cd expense-tracker-app
flutter pub get
flutter run --release
```

Your own build is signed with your computer's debug key, so it can't be installed over the downloaded app, or the other way round. Uninstalling the app deletes its data.

**Want to look around first?** This runs the app with made-up payments and never reads your SMS. It shares the app's database, so use an emulator or a phone without the real app:

```sh
flutter run -t tool/demo/main.dart
```

## How it works

```
SMS inbox → filter out OTPs and other messages → parse → match duplicates, refunds and transfers
          → encrypted database → categorise → overview, widget and notifications
```

| Part | Where |
|---|---|
| SMS parsing, pure Dart functions | [`lib/parsing`](lib/parsing) |
| On-device category model (MiniLM and a small trainable layer) | [`lib/categories`](lib/categories) |
| Encrypted storage (Drift, SQLite3MultipleCiphers) | [`lib/data`](lib/data) |
| Screens | [`lib/features`](lib/features) |
| Glass, bubbles and springs | [`lib/ui`](lib/ui), [`shaders`](shaders) |
| SMS reader, notifications and widget in Kotlin | [`android/app/src/main/kotlin`](android/app/src/main/kotlin/com/personal/expensetracker) |
| Model training script | [`tool/category_model`](tool/category_model) |

[AGENTS.md](AGENTS.md) describes the design decisions and rules in more detail.

## FAQ

**Does it upload my SMS or bank data?**
No. The release build has no internet permission, so it can't.

**Does it need my bank login?**
No. It only reads the messages your bank already sends you.

**Does it work without an internet connection?**
Yes, always. Categories are worked out on the phone too.

**Is there an iPhone version?**
No. iOS doesn't let apps read SMS.

**Why isn't it on Google Play?**
It's a personal project, and Google Play restricts which apps may read SMS.

**The widget or daily report comes late. What can I do?**
Some phones stop apps in the background to save battery. In Android's settings for the app, set battery use to Unrestricted.

## Contributing

Bug reports and pull requests are welcome, especially for bank message formats that aren't recognised.

> [!IMPORTANT]
> Never post a real bank message. Replace every name, number, amount and reference with made-up ones first.

Before you open a pull request:

```sh
flutter analyze
flutter test
```

After a change to the database tables, also run `dart run build_runner build`.

## Licence

[MIT](LICENSE). The bundled fonts, icons and language model keep their own licences, listed in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
