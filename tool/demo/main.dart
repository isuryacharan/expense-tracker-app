// The real app with a few months of made-up messages, for screenshots and for trying it out.
// It never reads the phone's own messages. Run with: flutter run -t tool/demo/main.dart
import 'dart:math';

import 'package:expense_tracker/categories/category_suggester.dart';
import 'package:expense_tracker/data/encrypted_database.dart';
import 'package:expense_tracker/main.dart';
import 'package:expense_tracker/sms/sms_message.dart';
import 'package:expense_tracker/sms/sms_reader.dart';
import 'package:expense_tracker/ui/bubble_painting.dart';
import 'package:material_ui/material_ui.dart';

import '../no_notifications.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  loadBubbleShader().ignore();
  runApp(
    ExpenseTrackerApp(
      reader: _DemoReader(),
      openDatabase: () async => (await openAppDatabase())!,
      deleteDatabase: deleteAppDatabase,
      loadSuggester: OnDeviceSuggester.load,
      notifications: NoNotifications(),
    ),
  );
}

class _DemoReader implements SmsReader {
  /// Name, lowest and highest amount, payments each month, and whether the card pays.
  static const _shops = [
    ('SWIGGY', 180, 640, 7, false),
    ('ZOMATO', 220, 780, 4, false),
    ('BIGBASKET', 600, 2400, 4, false),
    ('BLINKIT', 140, 620, 5, false),
    ('UBER', 110, 480, 7, false),
    ('SHELL', 1200, 2200, 2, true),
    ('AMAZON', 350, 3800, 3, true),
    ('MYNTRA', 900, 2600, 1, true),
    ('NETFLIX', 649, 649, 1, true),
    ('SPOTIFY', 119, 119, 1, true),
    ('AIRTEL', 799, 799, 1, false),
    ('APOLLO PHARMACY', 180, 900, 1, false),
    ('PVR CINEMAS', 420, 980, 1, true),
    ('IRCTC', 700, 2100, 1, false),
  ];

  final _inbox = _messages();

  static List<SmsMessage> _messages() {
    final random = Random(7);
    final now = DateTime.now();
    final found = <(DateTime, String, String)>[];
    for (var month = 0; month < 6; month++) {
      final start = DateTime(now.year, now.month - month);
      final days = DateTime(start.year, start.month + 1, 0).day;
      found.add((
        DateTime(start.year, start.month, 1, 9),
        'VM-HDFCBK',
        'Rs 85,000.00 credited to A/c XX1234 by NEFT from DEMO COMPANY. '
            'Avl bal Rs ${96000 - month * 3100}.00',
      ));
      for (final (name, low, high, count, isCard) in _shops) {
        for (var i = 0; i < count; i++) {
          final amount = low + random.nextInt(high - low + 1);
          found.add((
            DateTime(
              start.year,
              start.month,
              1 + random.nextInt(days),
              8 + random.nextInt(13),
              random.nextInt(60),
            ),
            isCard ? 'VM-ICICIB' : 'VM-HDFCBK',
            isCard
                ? 'Rs $amount.00 spent on ICICI Bank Credit Card XX9876 at $name'
                : 'Rs $amount.00 debited from A/c XX1234 to $name',
          ));
        }
      }
    }
    // Today always has something to show.
    for (final (minutes, name, amount) in [
      (25, 'SWIGGY', 342),
      (95, 'UBER', 186),
      (170, 'BIGBASKET', 1240),
    ]) {
      found.add((
        now.subtract(Duration(minutes: minutes)),
        'VM-HDFCBK',
        'Rs $amount.00 debited from A/c XX1234 to $name',
      ));
    }
    found
      ..removeWhere((message) => message.$1.isAfter(now))
      ..sort((a, b) => b.$1.compareTo(a.$1));
    return [
      for (final (index, (time, sender, body)) in found.indexed)
        SmsMessage(id: '${found.length - index}', sender: sender, receivedAt: time, body: body),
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
