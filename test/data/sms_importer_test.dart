import 'package:drift/native.dart';
import 'package:expense_tracker/data/app_database.dart';
import 'package:expense_tracker/data/sms_importer.dart';
import 'package:expense_tracker/parsing/parse_transaction.dart';
import 'package:expense_tracker/parsing/parsed_transaction.dart';
import 'package:expense_tracker/sms/sms_message.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_sms_reader.dart';

void main() {
  late FakeSmsReader reader;
  late AppDatabase database;
  late SmsImporter importer;

  setUp(() {
    reader = FakeSmsReader();
    database = AppDatabase(NativeDatabase.memory());
    importer = SmsImporter(reader, database);
  });
  tearDown(() => database.close());

  Future<List<SavedTransaction>> saved() => database.watchTransactions().first;

  test('imports the whole inbox once, without OTPs', () async {
    reader.inbox = [
      for (var id = 0; id < 700; id++)
        id.isEven ? fakeDebit(id) : fakeSms(id, '$id$id$id is your OTP'),
    ];
    await importer.import();
    expect(reader.readOffsets, [0, 300, 600]);
    expect(await saved(), hasLength(350));

    await importer.import();
    expect(await saved(), hasLength(350));
  });

  test('a big import updates the screens once', () async {
    reader.inbox = [for (var id = 0; id < 700; id++) fakeDebit(id)];
    final sizes = <int>[];
    final subscription = database.watchTransactions().listen((rows) => sizes.add(rows.length));
    addTearDown(subscription.cancel);
    await pumpEventQueue();
    await importer.import();
    await pumpEventQueue();
    expect(sizes, [0, 700]);
  });

  test('balance messages are saved and replaced by a new parser version', () async {
    reader.inbox = [
      fakeSms(0, 'Available balance in A/c XX1234 is Rs 900.00'),
      fakeSms(1, 'Rs 60 debited from A/c XX1234'),
    ];
    await importer.import();
    await importer.import();
    expect((await database.watchBalanceReports().first).single.balanceMinor, 90000);
    expect(await saved(), hasLength(1));

    await database.saveImportState(importedUpTo: DateTime(2026), parserVersion: parserVersion - 1);
    reader.inbox = [fakeSms(0, 'Hello')];
    await importer.import();
    expect(await database.watchBalanceReports().first, isEmpty);
  });

  test('then reads only recent messages', () async {
    reader.inbox = [fakeDebit(0)];
    await importer.import();
    reader.inbox = [fakeSms(-5, 'Rs 7.00 debited from A/c XX1234'), fakeDebit(0)];
    await importer.import();

    expect(reader.readSince, [null, fakeDebit(0).receivedAt.subtract(const Duration(days: 1))]);
    expect((await saved()).map((t) => t.amountMinor), [700, 100]);
  });

  test('two imports at once do not repeat anything', () async {
    reader.inbox = [fakeDebit(0), fakeDebit(1)];
    await Future.wait([importer.import(), importer.import()]);
    expect(await saved(), hasLength(2));
  });

  test('keeps messages apart when Android reuses an id', () async {
    reader.inbox = [fakeDebit(0)];
    await importer.import();
    final reused = fakeSms(-9, 'Rs 7.00 debited from A/c XX1234');
    reader.inbox = [
      SmsMessage(id: '0', sender: reused.sender, body: reused.body, receivedAt: reused.receivedAt),
    ];
    await importer.import();
    expect((await saved()).map((t) => t.amountMinor), [700, 100]);
  });

  test('a new parser version reads everything again and removes mistakes', () async {
    reader.inbox = [fakeDebit(0), fakeDebit(1)];
    await importer.import();
    await database.saveImportState(
      importedUpTo: DateTime(2026, 1, 5),
      parserVersion: parserVersion - 1,
    );
    // Stands in for a message that the new parser no longer accepts.
    reader.inbox = [fakeDebit(0), fakeSms(1, 'Hello')];
    await importer.import();
    expect(reader.readSince.last, isNull);
    expect((await saved()).map((t) => t.smsId), ['0']);
  });

  test('a failed read can be repeated', () async {
    reader
      ..inbox = [fakeDebit(0)]
      ..failReads = true;
    await expectLater(importer.import(), throwsA(isA<PlatformException>()));
    expect(await database.importState(), isNull);
    reader.failReads = false;
    await importer.import();
    expect(await saved(), hasLength(1));
  });

  test('saves links between messages', () async {
    reader.inbox = [
      fakeSms(1, 'Refund of Rs 500 from DEMO SHOP credited to your Card XX9876'),
      fakeSms(20, 'Rs 500 spent on Card XX9876'),
      fakeSms(21, 'INR 500.00 spent on DEMO Bank Card XX9876 at DEMO SHOP. Avl Lmt INR 9,000'),
    ];
    await importer.import();
    final [refund, purchase] = await saved();
    expect(refund.kind, TransactionKind.refund);
    expect(refund.relatedTo, purchase.id);
    expect(purchase.merchant, 'DEMO SHOP');
    expect((await database.duplicatesOf(purchase.id)).single.merchant, isNull);
  });
}
