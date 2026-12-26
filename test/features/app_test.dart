import 'dart:async';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:expense_tracker/data/app_database.dart';
import 'package:expense_tracker/features/accounts/account_card.dart';
import 'package:expense_tracker/features/home_screen.dart';
import 'package:expense_tracker/features/transactions/category_picker.dart';
import 'package:expense_tracker/features/transactions/transaction_format.dart';
import 'package:expense_tracker/features/transactions/transaction_rows.dart';
import 'package:expense_tracker/notifications/spending_notifications.dart';
import 'package:expense_tracker/parsing/categorise.dart' show Category;
import 'package:expense_tracker/main.dart';
import 'package:expense_tracker/sms/sms_message.dart';
import 'package:expense_tracker/sms/sms_reader.dart';
import 'package:expense_tracker/ui/app_page.dart';
import 'package:expense_tracker/ui/app_sheet.dart';
import 'package:expense_tracker/ui/bubble_field.dart';
import 'package:expense_tracker/ui/glass.dart';
import 'package:expense_tracker/ui/rolling_amount.dart';
import 'package:expense_tracker/ui/switches.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_notifications.dart';
import '../support/fake_sms_reader.dart';
import '../support/fake_suggester.dart';

void main() {
  late FakeSmsReader reader;
  late FakeSuggester suggester;
  late FakeNotifications notifications;
  var suggesterFails = false;
  late Future<AppDatabase> Function() openDatabase;
  var deletions = 0;
  setUp(() {
    // The size of a common phone.
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 3;
    reader = FakeSmsReader();
    suggester = FakeSuggester();
    notifications = FakeNotifications();
    suggesterFails = false;
    deletions = 0;
    openDatabase = () async =>
        AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
  });

  Widget app() => ExpenseTrackerApp(
    reader: reader,
    openDatabase: () => openDatabase(),
    deleteDatabase: () async => deletions++,
    loadSuggester: () async => suggesterFails ? throw StateError('no model') : suggester,
    notifications: notifications,
  );

  /// Does nothing while the permission or database screen covers the tabs.
  Future<void> openTab(WidgetTester tester, String label) async {
    final tab = find.descendant(of: find.byType(HomeTabs), matching: find.text(label));
    if (tab.evaluate().isEmpty) return;
    await tester.tap(tab);
    await tester.pumpAndSettle();
  }

  Future<void> openApp(WidgetTester tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await openTab(tester, 'Activity');
  }

  /// Waits for something that is saved between two animations.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 20));
    }
  }

  /// A bubble, not the row in the drawer.
  Finder bubble(String name) =>
      find.descendant(of: find.byType(BubbleField), matching: find.text(name));

  /// The category list is longer than the screen.
  Future<void> choose(WidgetTester tester, String category) async {
    final option = find.widgetWithText(CategoryOption, category).last;
    await tester.ensureVisible(option);
    await tester.pumpAndSettle();
    await tester.tap(option);
    await settle(tester);
  }

  /// Large amounts are drawn one digit at a time.
  Finder amount(String text) => find.byWidgetPredicate((w) => w is RollingAmount && w.text == text);

  Finder inSheet(String text) =>
      find.descendant(of: find.byType(AppSheet), matching: find.text(text));

  Finder pageTitle(String text) => find.widgetWithText(PageTitle, text);

  /// Overview keeps its details in a drawer at the bottom.
  Future<void> openDrawer(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('drawer handle')));
    await tester.pumpAndSettle();
  }

  /// Newest first by distance from the top of the screen.
  double top(WidgetTester tester, String text) => tester.getTopLeft(find.text(text)).dy;

  group('notifications', () {
    SmsMessage today(int id, String body) =>
        SmsMessage(id: '$id', sender: 'AD-DEMOBK-S', body: body, receivedAt: DateTime.now());

    // Without transactions there is no header to open the sheet from.
    setUp(() => reader.inbox = [today(9, 'Rs 5.00 debited from A/c XX1234 to DEMO')]);

    Future<void> openSheet(WidgetTester tester) async {
      await tester.pumpWidget(app());
      await settle(tester);
      await tester.tap(find.byTooltip('Notifications'));
      await tester.pumpAndSettle();
    }

    testWidgets('ask for permission once, because the report starts on', (tester) async {
      await tester.pumpWidget(app());
      await settle(tester);
      expect(notifications.requests, 1);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(app());
      await settle(tester);
      expect(notifications.requests, 1);
    });

    testWidgets('today’s spending follows the payments until it is turned off', (tester) async {
      reader.inbox = [today(1, 'Rs 40.00 debited from A/c XX1234 to DEMO TEA')];
      await openSheet(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(notifications.today, isNull);

      await tester.tap(find.text('Today’s spending'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1));
      expect(notifications.today?.title, '₹40 spent today');

      final next = today(2, 'Rs 60.00 debited from A/c XX1234 to DEMO SHOP');
      reader.inbox = [next, ...reader.inbox];
      reader.incomingController.add(next);
      await tester.pump(const Duration(seconds: 1));
      await settle(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(notifications.today?.title, '₹100 spent today');

      await tester.tap(find.text('Today’s spending'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1));
      expect(notifications.today, isNull);
    });

    testWidgets('the widget follows the payments once it is on the home screen', (tester) async {
      notifications.saved = const NotificationSettings(canAddWidget: true);
      await openSheet(tester);
      await tester.tap(find.text('Home screen widget'));
      await tester.pumpAndSettle();
      expect(notifications.widget, isNull);

      // Android asks for an update when the widget is placed.
      unawaited(notifications.onUpdate!((reportDay: null, smsArrivedAt: null)));
      for (var i = 0; i < 20 && notifications.widget == null; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(notifications.widget?.amount, '₹5');
      await settle(tester);
      expect(find.text('Home screen widget'), findsNothing);

      final next = today(2, 'Rs 60.00 debited from A/c XX1234 to DEMO SHOP');
      reader.inbox = [next, ...reader.inbox];
      reader.incomingController.add(next);
      await tester.pump(const Duration(seconds: 1));
      await settle(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(notifications.widget?.amount, '₹65');
    });

    testWidgets('the report can move to another hour or stop', (tester) async {
      await openSheet(tester);
      await tester.tap(find.text('9 pm'));
      await tester.pumpAndSettle();
      expect(notifications.saved.reportHour, 21);
      expect(find.textContaining('Every day at 9 pm'), findsOneWidget);
      await tester.tap(find.text('Daily report'));
      await tester.pumpAndSettle();
      expect(notifications.saved.sendsReport, isFalse);
      expect(find.text('9 pm'), findsNothing);
    });

    testWidgets('without permission both are off, and turning one on asks', (tester) async {
      notifications.isGranted = false;
      await openSheet(tester);
      expect(find.byWidgetPredicate((w) => w is GlassSwitch && w.isOn), findsNothing);
      notifications.isGranted = true;
      await tester.tap(find.text('Daily report'));
      await tester.pumpAndSettle();
      expect(notifications.requests, 2);
      expect(find.byWidgetPredicate((w) => w is GlassSwitch && w.isOn), findsOneWidget);
    });

    testWidgets('an open app writes the report with what just arrived', (tester) async {
      await tester.pumpWidget(app());
      await settle(tester);
      reader.inbox = [today(1, 'Rs 40.00 debited from A/c XX1234 to DEMO TEA')];
      unawaited(notifications.onUpdate!((reportDay: DateTime.now(), smsArrivedAt: null)));
      for (var i = 0; i < 20 && notifications.report == null; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(notifications.report?.title, '₹45 spent today');
      expect(notifications.report?.text, startsWith('2 payments · '));
    });

    testWidgets('Overview shows today only in the current month', (tester) async {
      reader.inbox = [
        today(1, 'Rs 40.00 debited from A/c XX1234 to DEMO TEA'),
        SmsMessage(
          id: '2',
          sender: 'AD-DEMOBK-S',
          body: 'Rs 60.00 debited from A/c XX1234 to DEMO SHOP',
          receivedAt: DateTime(DateTime.now().year, DateTime.now().month, 0, 12),
        ),
      ];
      await tester.pumpWidget(app());
      await settle(tester);
      expect(find.text('today'), findsOneWidget);
      await tester.tap(find.byTooltip('Previous month'));
      await tester.pumpAndSettle();
      expect(find.text('today'), findsNothing);
    });
  });

  group('accounts', () {
    setUp(() {
      reader.inbox = [
        fakeSms(0, 'Rs 40.00 debited from A/c XX1234 to DEMO TEA'),
        fakeSms(1, 'Rs 60.00 debited from A/c XX1234 to DEMO SHOP. Avl Bal Rs 1,000.00'),
        fakeSms(2, 'Rs 500 spent on Card XX9876 at DEMO MART. Avl Lmt Rs 7,500'),
      ];
    });

    Future<void> chooseOption(WidgetTester tester, String option) async {
      await tester.tap(find.byTooltip('Account options'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(option));
      await tester.pumpAndSettle();
    }

    testWidgets('show balances, and what is owed once the limit is entered', (tester) async {
      await openApp(tester);
      await openTab(tester, 'Accounts');
      expect(find.text('Savings accounts'), findsOneWidget);
      expect(find.text('Credit cards'), findsOneWidget);
      expect(amount('₹960'), findsOneWidget);
      expect(find.text('Estimated · last reported 5 Jan 2026'), findsOneWidget);
      expect(amount('₹7,500'), findsOneWidget);

      await tester.tap(find.widgetWithText(AccountCard, 'DEMOBK •• 9876'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Enter total limit'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'abc');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Enter an amount, such as 100000'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '10000');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('About ₹2,500 owed'), findsOneWidget);
    });

    testWidgets('can be renamed, retyped, hidden and merged', (tester) async {
      await openApp(tester);
      await openTab(tester, 'Accounts');
      await tester.tap(find.widgetWithText(AccountCard, 'DEMOBK •• 9876'));
      await tester.pumpAndSettle();
      await chooseOption(tester, 'Rename');
      await tester.enterText(find.byType(TextField), 'My card');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AccountCard, 'My card'), findsOneWidget);

      await chooseOption(tester, 'Change type');
      await tester.tap(find.text('Wallet'));
      await tester.pumpAndSettle();
      await chooseOption(tester, 'Hide');
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Credit cards'), findsNothing);
      await tester.tap(find.text('Hidden (1)'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('My card'));
      await tester.pumpAndSettle();
      await chooseOption(tester, 'Merge into…');
      await tester.tap(inSheet('DEMOBK •• 1234'));
      await tester.pumpAndSettle();
      expect(find.text('Hidden (1)'), findsNothing);
      await tester.tap(find.text('DEMOBK •• 1234'));
      await tester.pumpAndSettle();
      expect(find.text('Includes My card'), findsOneWidget);
      expect(find.text('₹500'), findsOneWidget);
      await tester.tap(find.text('Separate'));
      await tester.pumpAndSettle();
      expect(find.text('Includes My card'), findsNothing);
    });

    testWidgets('can be selected and merged together', (tester) async {
      reader.inbox = [...reader.inbox, fakeSms(3, 'Rs 70 spent on Card XX7777 at DEMO CAFE')];
      await openApp(tester);
      await openTab(tester, 'Accounts');
      final merge = find.widgetWithText(PillButton, 'Merge');
      bool canMerge() => tester.widget<PillButton>(merge).onPressed != null;

      await tester.tap(find.text('Select'));
      await tester.pumpAndSettle();
      expect(find.text('Select accounts'), findsOneWidget);
      await tester.tap(find.text('DEMOBK •• 9876'));
      await tester.pumpAndSettle();
      expect(canMerge(), isFalse);

      // Back only ends the selection.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Select'), findsOneWidget);

      await tester.longPress(find.text('DEMOBK •• 9876'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('DEMOBK •• 7777'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('DEMOBK •• 7777'));
      await tester.tap(find.text('DEMOBK •• 1234'));
      await tester.pumpAndSettle();
      expect(find.text('3 selected'), findsOneWidget);
      await tester.tap(merge);
      await tester.pumpAndSettle();
      await tester.tap(inSheet('DEMOBK •• 1234'));
      await tester.pumpAndSettle();
      expect(pageTitle('Accounts'), findsOneWidget);
      expect(find.text('DEMOBK •• 9876'), findsNothing);
      await tester.tap(find.text('DEMOBK •• 1234'));
      await tester.pumpAndSettle();
      expect(find.text('Includes DEMOBK •• 9876'), findsOneWidget);
      expect(find.text('Includes DEMOBK •• 7777'), findsOneWidget);
    });

    testWidgets('filter both other tabs', (tester) async {
      await openApp(tester);
      expect(find.widgetWithText(GlassChip, 'Cash'), findsNothing);
      final chip = find.widgetWithText(GlassChip, 'DEMOBK •• 9876');
      await tester.ensureVisible(chip);
      await tester.pumpAndSettle();
      await tester.tap(chip);
      await tester.pumpAndSettle();
      expect(find.text('DEMO MART'), findsOneWidget);
      expect(find.text('DEMO TEA'), findsNothing);

      await openTab(tester, 'Overview');
      expect(find.bySemanticsLabel(RegExp('Total spent from DEMOBK •• 9876')), findsOneWidget);
      await tester.tap(find.byTooltip('Choose account'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('All accounts'));
      await tester.pumpAndSettle();
      await openTab(tester, 'Activity');
      expect(find.text('DEMO TEA'), findsOneWidget);
    });
  });

  testWidgets('transactions can be merged and separated', (tester) async {
    reader.inbox = [
      fakeSms(0, 'Rs 40.00 debited from A/c XX1234 to DEMO TEA'),
      fakeSms(300, 'Rs 40.00 spent on Card XX9876 at OTHER CAFE'),
      fakeSms(600, 'Rs 90.00 debited from A/c XX1234 to DEMO SHOP'),
    ];
    await openApp(tester);
    await tester.tap(find.byTooltip('Select to merge'));
    await tester.pumpAndSettle();
    expect(find.text('Select duplicates'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(pageTitle('Activity'), findsOneWidget);

    await tester.longPress(find.text('DEMO TEA'));
    await tester.pumpAndSettle();
    final merge = find.widgetWithText(PillButton, 'Merge');
    expect(tester.widget<PillButton>(merge).onPressed, isNull);
    await tester.tap(find.text('OTHER CAFE'));
    await tester.pumpAndSettle();
    await tester.tap(merge);
    await tester.pumpAndSettle();
    await tester.tap(inSheet('DEMO TEA'));
    await tester.pumpAndSettle();
    expect(find.text('OTHER CAFE'), findsNothing);
    expect(find.text('DEMO SHOP'), findsOneWidget);

    await tester.tap(find.text('DEMO TEA'));
    await tester.pumpAndSettle();
    expect(find.text('Also reported by AD-DEMOBK-S'), findsOneWidget);
    await tester.tap(find.text('Separate'));
    await tester.pumpAndSettle();
    expect(find.text('Separate'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('OTHER CAFE'), findsOneWidget);
  });

  testWidgets('transactions can be merged from a category and an account', (tester) async {
    final now = DateTime.now();
    reader.inbox = [
      for (final (index, name) in ['DEMO ONE', 'OTHER TWO', 'LAST THREE'].indexed)
        SmsMessage(
          id: '$index',
          sender: 'AD-DEMOBK-S',
          body: 'Rs 40.00 debited from A/c XX1234 to $name',
          receivedAt: now.subtract(Duration(seconds: index)),
        ),
    ];
    Future<void> merge(String first, String kept) async {
      await tester.longPress(find.text(first));
      await tester.pumpAndSettle();
      await tester.tap(find.text(kept));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(PillButton, 'Merge'));
      await tester.pumpAndSettle();
      await tester.tap(inSheet(kept));
      await tester.pumpAndSettle();
      expect(find.text(first), findsNothing);
      expect(find.text(kept), findsOneWidget);
    }

    await openApp(tester);
    await openTab(tester, 'Overview');
    await tester.tap(bubble('Not sorted'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Select to merge'), findsOneWidget);

    // Back ends the selection and stays on the page.
    await tester.longPress(find.text('DEMO ONE'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Not sorted'), findsOneWidget);

    await merge('DEMO ONE', 'OTHER TWO');
    expect(amount('₹80'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await openTab(tester, 'Accounts');
    await tester.tap(find.text('DEMOBK •• 1234'));
    await tester.pumpAndSettle();
    await merge('OTHER TWO', 'LAST THREE');
    expect(find.widgetWithText(AccountCard, 'DEMOBK •• 1234'), findsOneWidget);
  });

  group('permission', () {
    testWidgets('explains why, then shows messages once granted', (tester) async {
      reader
        ..granted = false
        ..inbox = [fakeDebit(0)];
      await openApp(tester);
      expect(find.textContaining('Everything stays on this phone'), findsOneWidget);
      expect(reader.readOffsets, isEmpty);

      await tester.tap(find.widgetWithText(PillButton, 'Allow SMS access'));
      await tester.pumpAndSettle();
      await openTab(tester, 'Activity');
      expect(find.text('₹1'), findsOneWidget);
    });

    testWidgets('lets the user try again after denying', (tester) async {
      reader
        ..granted = false
        ..requestResult = SmsPermission.denied;
      await openApp(tester);
      await tester.tap(find.widgetWithText(PillButton, 'Allow SMS access'));
      await tester.pumpAndSettle();
      expect(find.textContaining('SMS access was denied'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
    });

    testWidgets('offers settings when blocked, and notices the change on return', (tester) async {
      reader
        ..granted = false
        ..requestResult = SmsPermission.blocked;
      await openApp(tester);
      await tester.tap(find.widgetWithText(PillButton, 'Allow SMS access'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open app settings'));
      expect(reader.settingsOpened, 1);

      reader.granted = true;
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();
      expect(find.text('No transactions yet'), findsOneWidget);
    });
  });

  group('database', () {
    testWidgets('offers to start again when it cannot be opened', (tester) async {
      final working = openDatabase;
      openDatabase = () async => throw Exception('no key');
      reader.inbox = [fakeDebit(0)];
      await openApp(tester);
      expect(find.text('Couldn’t open your saved transactions'), findsOneWidget);

      await tester.tap(find.text('Delete and start again'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(deletions, 0);

      openDatabase = working;
      await tester.tap(find.text('Delete and start again'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(deletions, 1);
      await openTab(tester, 'Activity');
      expect(find.text('₹1'), findsOneWidget);
    });
  });

  group('transaction list', () {
    testWidgets('shows that it is reading during the first import', (tester) async {
      reader.readGate = Completer();
      await tester.pumpWidget(app());
      for (var i = 0; i < 5; i++) {
        await tester.pump();
      }
      expect(find.text('Reading your messages…'), findsOneWidget);
      reader.readGate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('No transactions yet'), findsOneWidget);
    });

    testWidgets('shows only transactions, newest first', (tester) async {
      reader.inbox = [
        fakeDebit(0),
        fakeSms(1, '123456 is your OTP for login'),
        fakeSms(2, 'See you at 5', sender: '+919999900000'),
        fakeDebit(3),
      ];
      await openApp(tester);
      expect(top(tester, '₹1'), lessThan(top(tester, '₹4')));
      expect(find.byType(TransactionRow), findsNWidgets(2));
    });

    testWidgets('says when Android hides the inbox or the import breaks', (tester) async {
      reader.inbox = [fakeDebit(0)];
      await openApp(tester);
      final inbox = reader.inbox;
      Future<void> refresh() async {
        await tester.fling(find.text('₹1').last, const Offset(0, 400), 1000);
        await tester.pumpAndSettle();
      }

      reader.inbox = [];
      await refresh();
      expect(find.text('Android isn’t sharing your messages'), findsOneWidget);
      await tester.tap(find.text('Settings'));
      expect(reader.settingsOpened, 1);

      reader
        ..inbox = inbox
        ..readError = StateError('quotes a message');
      await refresh();
      expect(find.text('Error: StateError'), findsOneWidget);

      reader.readError = null;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Couldn’t check for new messages'), findsNothing);
    });

    testWidgets('explains what happened to recent messages', (tester) async {
      reader.inbox = [
        fakeDebit(0),
        fakeSms(1, 'Offer: Rs 500 credited to your wallet'),
        fakeSms(2, '123456 is your OTP for login'),
      ];
      await openApp(tester);
      await tester.tap(find.byTooltip('Missing a payment?'));
      await settle(tester);
      expect(find.textContaining('Added: ₹1 on 5 Jan 2026\n'), findsOneWidget);
      expect(find.textContaining('Skipped: looks like an advert (“Offer”)'), findsOneWidget);
      expect(find.textContaining('Skipped: one-time code'), findsOneWidget);
      expect(find.textContaining('123456'), findsNothing);
    });

    testWidgets('recovers from a read error', (tester) async {
      reader.failReads = true;
      await openApp(tester);
      expect(find.text('Couldn’t read your messages'), findsOneWidget);
      reader
        ..failReads = false
        ..inbox = [fakeDebit(0)];
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('₹1'), findsOneWidget);
    });

    testWidgets('adds a new transaction once the inbox has it', (tester) async {
      reader.inbox = [fakeDebit(9)];
      await openApp(tester);
      final arrived = fakeDebit(4);
      reader.incomingController
        ..add(fakeSms(3, '654321 is your OTP'))
        ..add(arrived);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(TransactionRow), findsOneWidget);

      reader.inbox = [arrived, ...reader.inbox];
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(top(tester, '₹5'), lessThan(top(tester, '₹10')));
    });

    testWidgets('marks failed, received and unclear transactions', (tester) async {
      reader.inbox = [
        fakeSms(1, 'Txn of Rs 1,500 on Card XX9876 at DEMO STORE declined'),
        fakeSms(2, 'Rs 700 credited to A/c XX1234 from DEMO FRIEND'),
        fakeSms(3, 'Txn of Rs 80 on A/c XX1234 successful'),
      ];
      await openApp(tester);
      expect(find.text('₹1,500'), findsOneWidget);
      expect(find.textContaining('Failed'), findsOneWidget);
      expect(find.text('+₹700'), findsOneWidget);
      expect(find.text('Needs review'), findsOneWidget);
    });
  });

  group('details', () {
    testWidgets('shows the fields, duplicates and original message', (tester) async {
      const body = 'INR 500.00 spent on DEMO Bank Card XX9876 at DEMO SHOP. Avl Lmt INR 9,000';
      reader.inbox = [
        fakeSms(1, 'Rs 500 spent on Card XX9876', sender: 'AD-OTHER-S'),
        fakeSms(2, body),
      ];
      await openApp(tester);
      expect(find.byType(TransactionRow), findsOneWidget);
      await tester.tap(find.text('DEMO SHOP'));
      await tester.pumpAndSettle();
      expect(find.text('DEMOBK •• 9876'), findsOneWidget);
      expect(find.text(body), findsOneWidget);
      expect(find.textContaining('AD-OTHER-S'), findsOneWidget);
    });

    testWidgets('says when the message was deleted', (tester) async {
      reader.inbox = [fakeDebit(0)];
      await openApp(tester);
      reader.inbox = [];
      await tester.tap(find.text('₹1'));
      await tester.pumpAndSettle();
      expect(find.text('This message is no longer in your SMS inbox.'), findsOneWidget);
    });

    testWidgets('opens the original payment of a refund', (tester) async {
      reader.inbox = [
        fakeSms(1, 'Refund of Rs 500 from DEMO SHOP credited to your Card XX9876'),
        fakeSms(20, 'Rs 500 spent on Card XX9876 at DEMO SHOP'),
      ];
      await openApp(tester);
      await tester.tap(find.text('+₹500'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Original payment'));
      await tester.pumpAndSettle();
      expect(find.text('Rs 500 spent on Card XX9876 at DEMO SHOP'), findsOneWidget);
    });
  });

  group('cash entry', () {
    Future<void> enter(WidgetTester tester, String label, String text) =>
        tester.enterText(find.widgetWithText(TextFormField, label), text);

    testWidgets('adds, edits and deletes', (tester) async {
      await openApp(tester);
      await tester.tap(find.byTooltip('Add cash entry'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Enter an amount'), findsOneWidget);

      await enter(tester, 'Amount', '49.50');
      await enter(tester, 'What was it for? (optional)', 'Vegetables');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Vegetables'), findsOneWidget);
      expect(find.text('₹49.50'), findsOneWidget);
      expect(find.textContaining('Cash paid'), findsOneWidget);

      await tester.tap(find.text('Vegetables'));
      await tester.pumpAndSettle();
      expect(find.text('49.50'), findsOneWidget);
      await tester.tap(find.text('Received'));
      await enter(tester, 'Amount', '60');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('+₹60'), findsOneWidget);

      await tester.tap(find.text('Vegetables'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Edit cash'), findsOneWidget);
      await tester.tap(find.byTooltip('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('No transactions yet'), findsOneWidget);
    });

    testWidgets('can have an earlier date', (tester) async {
      await openApp(tester);
      await tester.tap(find.byTooltip('Add cash entry'));
      await tester.pumpAndSettle();
      await enter(tester, 'Amount', '20');
      await tester.tap(find.text('Date'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Previous month'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('10'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      final now = DateTime.now();
      final expected = formatDate(DateTime(now.year, now.month - 1, 10));
      expect(find.textContaining(expected), findsOneWidget);
      expect(find.text('Cash'), findsOneWidget);
    });
  });

  group('categories', () {
    SmsMessage paid(int id, String merchant) =>
        fakeSms(id, 'Rs ${id + 1}.00 debited from A/c XX1234 to $merchant');

    testWidgets('one choice sorts every payment to a merchant', (tester) async {
      reader.inbox = [
        paid(0, 'DEMO PERSON'),
        paid(1, 'DEMO STORE'),
        paid(2, 'Demo Store'),
        paid(3, 'NETFLIX'),
      ];
      await openApp(tester);
      expect(find.text('Subscriptions'), findsOneWidget);
      expect(find.text('Choose category'), findsNWidgets(3));

      await tester.tap(find.text('2 places need a category'));
      await tester.pumpAndSettle();
      // The most frequent merchant comes first.
      expect(find.text('2 to sort'), findsOneWidget);
      expect(find.text('DEMO STORE'), findsOneWidget);
      expect(find.textContaining('2 payments'), findsOneWidget);
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      expect(find.text('DEMO PERSON'), findsOneWidget);
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      expect(find.text('DEMO STORE'), findsOneWidget);

      await tester.tap(find.text('All categories'));
      await tester.pumpAndSettle();
      expect(find.text('Only this one'), findsNothing);
      await choose(tester, 'Groceries');
      expect(find.text('DEMO STORE'), findsNothing);
      expect(find.text('1 to sort'), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Groceries'), findsNWidgets(2));
      expect(find.text('One place needs a category'), findsOneWidget);
    });

    testWidgets('a choice can be for one payment only', (tester) async {
      reader.inbox = [paid(0, 'DEMO STORE'), paid(1, 'DEMO STORE')];
      await openApp(tester);
      await tester.tap(find.text('₹1'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Choose category'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Only this one'));
      await tester.pumpAndSettle();
      await choose(tester, 'Health');
      expect(find.text('Health'), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Health'), findsOneWidget);
      expect(find.text('Choose category'), findsOneWidget);
    });

    testWidgets('a cash entry suggests a category that can be changed', (tester) async {
      await openApp(tester);
      await tester.tap(find.byTooltip('Add cash entry'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextFormField, 'Amount'), '20');
      await tester.enterText(
        find.widgetWithText(TextFormField, 'What was it for? (optional)'),
        'Tea',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Food and dining'));
      await tester.pumpAndSettle();
      await choose(tester, 'Family and friends');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Family and friends'), findsOneWidget);
      expect(find.text('To sort'), findsNothing);
    });

    testWidgets('a suggestion can be confirmed or changed', (tester) async {
      suggester.answers = {
        'DEMO BUNK': (sure: Category.fuel, guesses: [Category.fuel, Category.bills]),
        'DEMO STORE': (sure: Category.shopping, guesses: [Category.shopping, Category.other]),
        'DEMO PERSON': (sure: null, guesses: [Category.gifts, Category.family]),
      };
      reader.inbox = [
        paid(0, 'DEMO BUNK'),
        paid(1, 'DEMO STORE'),
        paid(2, 'DEMO PERSON'),
        paid(3, 'NETFLIX'),
      ];
      await openApp(tester);
      expect(find.text('Fuel · Suggested'), findsOneWidget);
      expect(find.text('Subscriptions'), findsOneWidget);
      expect(find.text('Choose category'), findsOneWidget);

      // The one that needs an answer comes first, with its guesses on top.
      await tester.tap(find.text('3 places need a category'));
      await tester.pumpAndSettle();
      expect(find.text('DEMO PERSON'), findsOneWidget);
      await tester.tap(find.text('All categories'));
      await tester.pumpAndSettle();
      expect(top(tester, 'Best guesses'), lessThan(top(tester, 'Everyday')));
      Navigator.pop(tester.element(find.text('Best guesses')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(GlassBubble, 'Gifts and donations'));
      await settle(tester);

      expect(find.text('DEMO BUNK'), findsOneWidget);
      expect(find.text('Suggested: Fuel'), findsOneWidget);
      await tester.tap(find.widgetWithText(GlassBubble, 'Fuel'));
      await settle(tester);
      expect(find.text('DEMO BUNK'), findsNothing);
      expect(suggester.learned, {'DEMO PERSON': Category.gifts, 'DEMO BUNK': Category.fuel});

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Fuel'), findsOneWidget);
      await tester.tap(find.text('DEMO STORE'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Tap to confirm or change'), findsOneWidget);
      await tester.tap(find.text('Shopping'));
      await tester.pumpAndSettle();
      await choose(tester, 'Health');
      expect(find.textContaining('Tap to confirm or change'), findsNothing);
      expect(suggester.learned['DEMO STORE'], Category.health);
    });

    testWidgets('"Only this one" and automatic categories are not learned', (tester) async {
      reader.inbox = [paid(0, 'DEMO STORE'), paid(1, 'DEMO STORE'), paid(2, 'NETFLIX')];
      await openApp(tester);
      await tester.tap(find.text('₹1'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Choose category'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Only this one'));
      await tester.pumpAndSettle();
      await choose(tester, 'Health');
      expect(suggester.learned, isEmpty);
    });

    testWidgets('without the model, the app asks', (tester) async {
      suggesterFails = true;
      reader.inbox = [paid(0, 'DEMO STORE')];
      await openApp(tester);
      expect(find.text('Choose category'), findsOneWidget);
      await openTab(tester, 'Overview');
      await openDrawer(tester);
      expect(find.textContaining('Suggestions don’t work'), findsOneWidget);
    });

    testWidgets('income and failed payments are not asked about', (tester) async {
      reader.inbox = [
        fakeSms(1, 'Txn of Rs 1,500 on Card XX9876 at DEMO STORE declined'),
        fakeSms(2, 'Rs 700 credited to A/c XX1234 from DEMO FRIEND'),
      ];
      await openApp(tester);
      expect(find.text('Choose category'), findsNothing);
      expect(find.text('To sort'), findsNothing);
    });
  });

  group('overview', () {
    final now = DateTime.now();
    SmsMessage sms(int id, DateTime at, String body) =>
        SmsMessage(id: '$id', sender: 'AD-DEMOBK-S', body: body, receivedAt: at);
    final lastMonth = DateTime(now.year, now.month - 1);
    String monthName(DateTime month) => '${shortMonth(month)} ${month.year}';

    testWidgets('shows totals, and opens a category', (tester) async {
      tester.view.physicalSize = const Size(1080, 4800);
      addTearDown(tester.view.reset);
      reader.inbox = [
        sms(1, now, 'Rs 300 debited from A/c XX1234 to NETFLIX'),
        sms(2, now, 'Rs 200 debited from A/c XX1234 to DEMO PERSON'),
        sms(3, now, 'Rs 9,000 credited to A/c XX1234 from DEMO EMPLOYER'),
        sms(4, now, 'Rs 2,000 withdrawn from A/c XX1234 at DEMO ATM'),
        sms(5, lastMonth, 'Rs 100 debited from A/c XX1234 to NETFLIX'),
      ];
      await openApp(tester);
      await openTab(tester, 'Overview');
      expect(amount('₹500'), findsOneWidget);
      expect(find.textContaining('₹400 more than by this day in'), findsOneWidget);
      await openDrawer(tester);
      expect(find.text('₹9,000'), findsOneWidget);
      expect(find.text('₹2,000'), findsOneWidget);
      double row(String name) => tester.getTopLeft(find.widgetWithText(AppRow, name)).dy;
      expect(row('Subscriptions'), lessThan(row('Not sorted')));

      await openDrawer(tester);
      await tester.tap(bubble('Subscriptions'));
      await tester.pumpAndSettle();
      expect(amount('₹300'), findsOneWidget);
      expect(find.text('NETFLIX'), findsOneWidget);
      expect(find.text('DEMO PERSON'), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(bubble('Subscriptions'), findsOneWidget);
    });

    testWidgets('shows investments apart, and how good suggestions are', (tester) async {
      tester.view.physicalSize = const Size(1080, 4800);
      addTearDown(tester.view.reset);
      suggester.accuracy = (choices: 12, suggested: 5, right: 4);
      reader.inbox = [
        sms(1, now, 'Rs 300 debited from A/c XX1234 to NETFLIX'),
        sms(2, now, 'Rs 5,000 debited from A/c XX1234 to ZERODHA'),
      ];
      await openApp(tester);
      await openTab(tester, 'Overview');
      expect(amount('₹300'), findsOneWidget);
      await openDrawer(tester);
      expect(find.widgetWithText(AppRow, '₹300'), findsNWidgets(2)); // Category and merchant.
      expect(find.textContaining('12 merchants you sorted'), findsOneWidget);
      await tester.tap(find.text('Investments and savings'));
      await tester.pumpAndSettle();
      expect(find.text('ZERODHA'), findsOneWidget);
    });

    testWidgets('dragging the drawer up does not check for messages', (tester) async {
      reader.inbox = [sms(1, now, 'Rs 300 debited from A/c XX1234 to NETFLIX')];
      await openApp(tester);
      await openTab(tester, 'Overview');
      final handle = tester.getCenter(find.byKey(const Key('drawer handle')));
      final finger = await tester.startGesture(handle);
      for (var i = 0; i < 30; i++) {
        await finger.moveBy(const Offset(0, -18));
        await tester.pump(const Duration(milliseconds: 16));
        // Off the screen until something is pulled.
        expect(find.text('Pull to check').hitTestable(), findsNothing);
      }
      await finger.up();
      await tester.pumpAndSettle();
      expect(find.text('By category').hitTestable(), findsOneWidget);
    });

    testWidgets('the chart follows an older month', (tester) async {
      final old = DateTime(now.year, now.month - 6);
      reader.inbox = [sms(1, old, 'Rs 100 debited from A/c XX1234 to DEMO STORE')];
      await openApp(tester);
      await openTab(tester, 'Overview');
      expect(find.textContaining('6 months to'), findsNothing);
      for (var i = 0; i < 6; i++) {
        await tester.tap(find.byTooltip('Previous month'));
        await tester.pumpAndSettle();
      }
      expect(find.text('6 months to ${monthName(old)}'), findsOneWidget);
    });

    testWidgets('changes month with the arrows and the chart', (tester) async {
      reader.inbox = [
        sms(1, now, 'Rs 300 debited from A/c XX1234 to NETFLIX'),
        sms(2, lastMonth, 'Rs 100 debited from A/c XX1234 to DEMO STORE'),
      ];
      await openApp(tester);
      await openTab(tester, 'Overview');
      expect(find.text(monthTitle(now, now)), findsOneWidget);

      await tester.tap(find.byTooltip('Previous month'));
      await tester.pumpAndSettle();
      expect(find.text(monthTitle(lastMonth, now)), findsOneWidget);
      expect(amount('₹100'), findsOneWidget);
      final previous = find.byWidgetPredicate(
        (widget) => widget is RoundButton && widget.tooltip == 'Previous month',
      );
      expect(tester.widget<RoundButton>(previous).onPressed, isNull);

      await tester.tap(find.text(shortMonth(now)));
      await tester.pumpAndSettle();
      expect(find.text(monthTitle(now, now)), findsOneWidget);
    });
  });

  for (final (name, size, scale) in [
    ('a small phone with large text', const Size(960, 1920), 1.6),
    ('a tablet', const Size(2400, 3600), 1.0),
  ]) {
    // A layout that doesn't fit fails the test.
    testWidgets('every screen fits $name, in the dark', (tester) async {
      tester.view.physicalSize = size;
      tester.platformDispatcher
        ..textScaleFactorTestValue = scale
        ..platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final now = DateTime.now();
      reader.inbox = [
        for (final (index, body) in [
          'Rs 40.00 debited from A/c XX1234 to DEMO TEA. Avl Bal Rs 12,34,567.00',
          'Rs 1,23,456.50 spent on Card XX9876 at A SHOP WITH A VERY LONG NAME INDEED',
          'Rs 700 credited to A/c XX1234 from DEMO FRIEND',
          'Rs 300 debited from A/c XX1234 to NETFLIX',
        ].indexed)
          SmsMessage(
            id: '$index',
            sender: 'AD-DEMOBK-S',
            body: body,
            receivedAt: now.subtract(Duration(minutes: index)),
          ),
      ];
      Future<void> open(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.pumpAndSettle();
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      Future<void> back() async {
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      }

      await openApp(tester);
      await open(find.text('To sort'));
      await open(find.text('All categories'));
      await back();
      await back();
      await open(find.byTooltip('Add cash entry'));
      await open(find.text('Date'));
      await back();
      await back();
      await open(find.byType(TransactionRow).first);
      await back();
      await openTab(tester, 'Accounts');
      await open(find.byType(AccountCard).first);
      await open(find.byTooltip('Account options'));
      await open(find.text('Rename'));
      await back();
      await back();
      await openTab(tester, 'Overview');
      await openDrawer(tester);
      expect(find.text('By category'), findsOneWidget);
      await back();
      expect(find.text('By category').hitTestable(), findsNothing);
    });
  }

  test('formatMoney', () {
    expect(formatMoney(5, 'INR'), '₹0.05');
    expect(formatMoney(99999, 'INR'), '₹999.99');
    expect(formatMoney(12345650, 'INR'), '₹1,23,456.50');
    expect(formatMoney(1234567800, 'INR'), '₹1,23,45,678');
    expect(formatMoney(123456799, 'USD'), 'USD 1,234,567.99');
  });

  test('formatCompact', () {
    expect(formatCompact(95000), '₹950');
    expect(formatCompact(1234500), '₹12k');
    expect(formatCompact(9999900), '₹1L');
    expect(formatCompact(12500000), '₹1.3L');
    expect(formatCompact(-50000), '−₹500');
  });

  test('formatDay', () {
    final now = DateTime(2026, 1, 5, 8);
    expect(formatDay(DateTime(2026, 1, 5, 23), now), 'Today');
    expect(formatDay(DateTime(2026, 1, 4), now), 'Yesterday');
    expect(formatDay(DateTime(2026, 1, 3), now), '3 Jan 2026');
  });

  test('formatDateTime', () {
    expect(formatDateTime(DateTime(2026, 1, 5, 15, 4)), '5 Jan 2026, 3:04 pm');
    expect(formatDateTime(DateTime(2026, 12, 25, 0, 30)), '25 Dec 2026, 12:30 am');
  });
}
