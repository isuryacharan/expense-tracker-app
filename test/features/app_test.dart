import 'dart:async';

import 'package:expense_tracker/features/messages/message_list_screen.dart';
import 'package:expense_tracker/main.dart';
import 'package:expense_tracker/sms/sms_message.dart';
import 'package:expense_tracker/sms/sms_reader.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeSmsReader implements SmsReader {
  bool granted = true;
  SmsPermission requestResult = SmsPermission.granted;
  List<SmsMessage> inbox = [];
  bool failReads = false;
  Completer<void>? readGate;
  int settingsOpened = 0;
  final readOffsets = <int>[];
  final incomingController = StreamController<SmsMessage>.broadcast();

  @override
  Future<bool> hasPermission() async => granted;

  @override
  Future<SmsPermission> requestPermission() async => requestResult;

  @override
  Future<void> openAppSettings() async => settingsOpened++;

  @override
  Future<List<SmsMessage>> getMessages({
    DateTime? since,
    required int limit,
    required int offset,
  }) async {
    await readGate?.future;
    if (failReads) throw PlatformException(code: 'READ_FAILED');
    readOffsets.add(offset);
    return inbox.skip(offset).take(limit).toList();
  }

  @override
  Stream<SmsMessage> get incoming => incomingController.stream;
}

SmsMessage fakeSms(int id, String body, {String sender = 'AD-DEMOBK-S'}) => SmsMessage(
  id: '$id',
  sender: sender,
  body: body,
  receivedAt: DateTime(2026, 1, 5, 15, 4).subtract(Duration(minutes: id)),
);

SmsMessage fakeDebit(int id) => fakeSms(id, 'Rs ${id + 1}.00 debited from A/c XX1234');

void main() {
  late FakeSmsReader reader;
  setUp(() => reader = FakeSmsReader());

  Future<void> openApp(WidgetTester tester) async {
    await tester.pumpWidget(ExpenseTrackerApp(reader: reader));
    await tester.pumpAndSettle();
  }

  group('permission', () {
    testWidgets('explains why, then shows messages once granted', (tester) async {
      reader
        ..granted = false
        ..inbox = [fakeDebit(0)];
      await openApp(tester);
      expect(find.textContaining('Everything stays on this phone'), findsOneWidget);
      expect(reader.readOffsets, isEmpty);

      await tester.tap(find.widgetWithText(FilledButton, 'Allow SMS access'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Rs 1.00 debited'), findsOneWidget);
    });

    testWidgets('lets the user try again after denying', (tester) async {
      reader
        ..granted = false
        ..requestResult = SmsPermission.denied;
      await openApp(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Allow SMS access'));
      await tester.pumpAndSettle();
      expect(find.textContaining('SMS access was denied'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
    });

    testWidgets('offers settings when blocked, and notices the change on return', (tester) async {
      reader
        ..granted = false
        ..requestResult = SmsPermission.blocked;
      await openApp(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Allow SMS access'));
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
      expect(find.text('No transaction messages yet'), findsOneWidget);
    });
  });

  group('message list', () {
    testWidgets('shows a spinner while reading', (tester) async {
      reader.readGate = Completer();
      await tester.pumpWidget(ExpenseTrackerApp(reader: reader));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      reader.readGate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('shows only transactions, newest first', (tester) async {
      reader.inbox = [
        fakeDebit(0),
        fakeSms(1, '123456 is your OTP for login'),
        fakeSms(2, 'See you at 5', sender: '+919999900000'),
        fakeDebit(3),
      ];
      await openApp(tester);
      final newer = tester.getTopLeft(find.textContaining('Rs 1.00'));
      final older = tester.getTopLeft(find.textContaining('Rs 4.00'));
      expect(newer.dy, lessThan(older.dy));
      expect(find.textContaining('OTP'), findsNothing);
      expect(find.textContaining('See you'), findsNothing);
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
      expect(find.textContaining('Rs 1.00'), findsOneWidget);
    });

    testWidgets('adds new transactions at the top and ignores new OTPs', (tester) async {
      reader.inbox = [fakeDebit(0)];
      await openApp(tester);
      reader.incomingController
        ..add(fakeSms(8, '654321 is your OTP'))
        ..add(fakeDebit(9));
      await tester.pumpAndSettle();
      final arrived = tester.getTopLeft(find.textContaining('Rs 10.00'));
      final existing = tester.getTopLeft(find.textContaining('Rs 1.00'));
      expect(arrived.dy, lessThan(existing.dy));
      expect(find.textContaining('OTP'), findsNothing);
    });

    testWidgets('reads older messages while scrolling, without repeats', (tester) async {
      reader.inbox = [
        for (var id = 0; id < 1000; id++) id % 20 == 0 ? fakeDebit(id) : fakeSms(id, 'Hello'),
      ];
      await openApp(tester);
      expect(reader.readOffsets, [0, 300]);

      final last = find.text('Rs 981.00 debited from A/c XX1234');
      await tester.scrollUntilVisible(last, 400, scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      expect(last, findsOneWidget);
      expect(reader.readOffsets, [0, 300, 600, 900]);
    });
  });

  test('formatReceivedAt', () {
    expect(formatReceivedAt(DateTime(2026, 1, 5, 15, 4)), '5 Jan 2026, 3:04 pm');
    expect(formatReceivedAt(DateTime(2026, 12, 25, 0, 30)), '25 Dec 2026, 12:30 am');
  });
}
