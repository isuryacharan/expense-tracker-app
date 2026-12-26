import 'dart:async';

import 'package:expense_tracker/sms/sms_message.dart';
import 'package:expense_tracker/sms/sms_reader.dart';
import 'package:flutter/services.dart';

class FakeSmsReader implements SmsReader {
  bool granted = true;
  SmsPermission requestResult = SmsPermission.granted;
  List<SmsMessage> inbox = [];
  bool failReads = false;
  Error? readError;
  Completer<void>? readGate;
  int settingsOpened = 0;
  final readOffsets = <int>[];
  final readSince = <DateTime?>[];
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
    if (readError case final error?) throw error;
    readOffsets.add(offset);
    readSince.add(since);
    return inbox
        .where((sms) => since == null || !sms.receivedAt.isBefore(since))
        .skip(offset)
        .take(limit)
        .toList();
  }

  @override
  Future<SmsMessage?> getMessage(String id) async => inbox.where((sms) => sms.id == id).firstOrNull;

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
