// The real app with thousands of made-up messages, reporting how long the UI isolate is blocked.
// Build with: flutter build apk --release -t tool/perf/main.dart. For an emulator, not the phone.
// ignore_for_file: avoid_print
import 'dart:async';
import 'dart:math';

import 'package:expense_tracker/categories/category_suggester.dart';
import 'package:expense_tracker/data/encrypted_database.dart';
import 'package:expense_tracker/main.dart';
import 'package:expense_tracker/notifications/spending_notifications.dart';
import 'package:expense_tracker/sms/sms_message.dart';
import 'package:expense_tracker/sms/sms_reader.dart';
import 'package:expense_tracker/ui/bubble_painting.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final clock = Stopwatch()..start();
  var last = 0;
  Timer.periodic(const Duration(milliseconds: 2), (_) {
    final now = clock.elapsedMilliseconds;
    if (now - last > 16) print('PERF at $now blocked ${now - last}');
    last = now;
  });
  unawaited(loadBubbleShader());
  runApp(
    ExpenseTrackerApp(
      reader: _MadeUpReader(),
      openDatabase: () async => (await openAppDatabase())!,
      deleteDatabase: deleteAppDatabase,
      loadSuggester: OnDeviceSuggester.load,
      notifications: _NoNotifications(),
    ),
  );
}

class _MadeUpReader implements SmsReader {
  static const _first = ['SRI', 'NEW', 'ROYAL', 'CITY', 'GREEN', 'BALAJI', 'METRO', 'STAR'];
  static const _second = ['LAKSHMI', 'KRISHNA', 'DELUXE', 'ANAND', 'MODERN', 'GANESH', 'TIRUMALA'];
  static const _third = ['STORES', 'ENTERPRISES', 'TRADERS', 'AGENCY', 'PALACE', 'CENTRE', 'MART'];

  final _inbox = _messages();

  static List<SmsMessage> _messages() {
    final random = Random(1);
    final now = DateTime.now();
    String pick(List<String> words) => words[random.nextInt(words.length)];
    return [
      for (var i = 0; i < 6000; i++)
        SmsMessage(
          id: '$i',
          sender: 'AD-DEMOBK-S',
          receivedAt: now.subtract(Duration(hours: i)),
          body: i % 3 == 0
              ? 'Your parcel $i is out for delivery today. Thank you for shopping with DEMO.'
              : 'Rs ${100 + i % 20}.00 debited from A/c ${i % 4 == 0 ? 'XX5678' : 'XX1234'} to ${pick(_first)} ${pick(_second)} '
                    '${pick(_third)}. UPI Ref ${600000000000 + i}.${i > 40 ? ' Avl bal Rs 12,345.00' : ''}',
        ),
    ];
  }

  @override
  Future<List<SmsMessage>> getMessages({
    DateTime? since,
    required int limit,
    required int offset,
  }) async => _inbox
      .where((sms) => since == null || !sms.receivedAt.isBefore(since))
      .skip(offset)
      .take(limit)
      .toList();

  @override
  Future<SmsMessage?> getMessage(String id) async =>
      _inbox.where((sms) => sms.id == id).firstOrNull;
  @override
  Stream<SmsMessage> get incoming => const Stream.empty();
  @override
  Future<bool> hasPermission() async => true;
  @override
  Future<SmsPermission> requestPermission() async => SmsPermission.granted;
  @override
  Future<void> openAppSettings() async {}
}

class _NoNotifications implements SpendingNotifications {
  @override
  Future<NotificationSettings> settings() async =>
      const NotificationSettings(wasAsked: true, hasWidget: true);
  @override
  Future<void> save(NotificationSettings settings) async {}
  @override
  Future<void> requestPermission() async {}
  @override
  Future<void> showToday(NotificationText? text) async {}
  @override
  Future<void> showReport(NotificationText text) async {}
  @override
  Future<void> showWidget(WidgetContent content) async {}
  @override
  Future<void> addWidget() async {}
  @override
  Future<void> listen(Future<void> Function(UpdateRequest request) onUpdate) async {}
  @override
  Future<void> stopListening() async {}
}
