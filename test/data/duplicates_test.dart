import 'package:drift/native.dart';
import 'package:expense_tracker/data/app_database.dart';
import 'package:expense_tracker/data/sms_importer.dart';
import 'package:expense_tracker/parsing/parsed_transaction.dart';
import 'package:expense_tracker/sms/sms_message.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_sms_reader.dart';

/// Minutes after the first message, sender and message.
typedef _Sms = (num, String, String);

void main() {
  late AppDatabase database;
  late FakeSmsReader reader;
  setUp(() => database = AppDatabase(NativeDatabase.memory()));
  tearDown(() => database.close());

  Future<List<SavedTransaction>> import(List<_Sms> messages) async {
    final inbox = [
      for (final (index, (minute, sender, body)) in messages.indexed)
        SmsMessage(
          id: '$index',
          sender: sender,
          body: body,
          receivedAt: DateTime(2026, 1, 5, 12).add(Duration(seconds: (minute * 60).round())),
        ),
    ];
    reader = FakeSmsReader()..inbox = inbox.reversed.toList();
    await SmsImporter(reader, database).import();
    return database.watchTransactions().first;
  }

  const bank = 'VM-HDFCBK-S';
  const debit = 'Rs 500.00 debited from A/c XX1234 to DEMO STORE on 05-01-26';

  group('one payment', () {
    final cases = <String, List<_Sms>>{
      'bank and app without an account number': [
        (0, bank, '$debit. UPI Ref 600000000001'),
        (1, 'VM-PHONPE-S', 'Paid Rs 500 to DEMO STORE via UPI'),
      ],
      'UPI id in one, name in the other': [
        (0, bank, 'Rs 500.00 debited from A/c XX1234 to VPA demo.store@okbank on 05-01-26'),
        (1, bank, 'Sent Rs.500.00 From HDFC Bank A/C *1234 To DEMO STORE On 05/01/26'),
      ],
      'shortened name': [
        (0, bank, 'Rs 500.00 debited from A/c XX1234 to DEMO STOR on 05-01-26'),
        (1, bank, 'Rs 500 spent from A/c XX1234 at DEMO STORE PVT LTD'),
      ],
      'phone number as UPI id': [
        (0, bank, 'Rs 500.00 debited from A/c XX1234 to VPA 9800000000@okbank on 05-01-26'),
        (1, bank, 'Sent Rs.500.00 From HDFC Bank A/C *1234 To RAVI DEMO On 05/01/26'),
      ],
      'different kinds of reference': [
        (0, bank, '$debit. UPI Ref 600000000001'),
        (1, bank, 'Sent Rs.500 From HDFC Bank A/C *1234 To DEMO STORE. Txn ID HDF9900112'),
      ],
      'debit card and its account': [
        (0, bank, 'Rs 500.00 spent on Debit Card XX9876 at DEMO STORE on 05-01-26'),
        (0, bank, debit),
      ],
      'the same balance twice': [
        (0, bank, '$debit. Avl Bal Rs 1,000'),
        (20, bank, '$debit. Avl Bal Rs 1,000'),
      ],
      'the shop confirms it': [
        (0, bank, debit),
        (2, 'AD-DEMOST-S', 'We have received your payment of Rs 500. Txn ID 9900112233. Thank you'),
      ],
      'the shop confirms it with the same reference': [
        (0, bank, '$debit. UPI Ref 600000000001'),
        (2, 'AD-DEMOST-S', 'Payment of Rs 500 received. UPI Ref 600000000001. Thank you'),
      ],
    };
    for (final MapEntry(key: name, value: messages) in cases.entries) {
      test(name, () async {
        final rows = await import(messages);
        expect([for (final t in rows) '${t.direction.name} ${t.merchant}'], hasLength(1));
        expect(rows.single.direction.name, 'debit');
        expect(rows.single.isSelfTransfer, isFalse);
      });
    }
  });

  test('merging accounts finds their duplicates, and separating undoes it', () async {
    await import([
      (0, bank, 'Rs 500.00 debited from A/c XX1234 on 05-01-26. Avl Bal Rs 1,000'),
      (1, bank, 'Rs 500 spent on Card XX7777 at DEMO STORE'),
    ]);
    Future<int> count() async => (await database.watchTransactions().first).length;
    expect(await count(), 2);
    await database.mergeAccounts(['HDFC Bank|7777'], into: 'HDFC Bank|1234');
    expect(await count(), 1);
    await database.separateAccount('HDFC Bank|7777');
    expect(await count(), 2);
  });

  group('the owner', () {
    const other = 'Paid Rs 500 to OTHER CAFE via UPI';
    Future<List<SavedTransaction>> shown() => database.watchTransactions().first;
    Future<void> importAgain() async {
      await database.saveImportState(importedUpTo: DateTime(2026), parserVersion: 0);
      await SmsImporter(reader, database).import();
    }

    test('can merge anything, which stays after another import', () async {
      var rows = await import([(0, bank, debit), (300, 'VM-PHONPE-S', other)]);
      final kept = rows.singleWhere((t) => t.merchant == 'OTHER CAFE');
      final merged = rows.singleWhere((t) => t != kept);
      await database.mergeTransactions([merged.id], into: kept.id);
      await importAgain();
      rows = await shown();
      expect(rows.single.id, kept.id);
      expect((await database.duplicatesOf(kept.id)).single.id, merged.id);

      await database.separateTransaction(merged.id);
      await importAgain();
      expect(await shown(), hasLength(2));
    });

    test('can separate what the app merged', () async {
      final rows = await import([
        (0, bank, debit),
        (1, 'VM-PHONPE-S', 'Paid Rs 500 to DEMO STORE via UPI'),
      ]);
      await database.separateTransaction((await database.duplicatesOf(rows.single.id)).single.id);
      await importAgain();
      expect(await shown(), hasLength(2));
    });

    test('merges the duplicates that a transaction already has', () async {
      final rows = await import([
        (0, bank, debit),
        (1, 'VM-PHONPE-S', 'Paid Rs 500 to DEMO STORE via UPI'),
        (300, 'VM-PHONPE-S', other),
      ]);
      expect(rows, hasLength(2));
      final kept = rows.singleWhere((t) => t.merchant == 'OTHER CAFE');
      await database.mergeTransactions([
        for (final t in rows)
          if (t != kept) t.id,
      ], into: kept.id);
      expect((await shown()).single.id, kept.id);
      expect(await database.duplicatesOf(kept.id), hasLength(2));
    });

    test('can merge a cash entry into a message', () async {
      await import([(0, bank, debit)]);
      await database.saveCashEntry(
        amountMinor: 50000,
        direction: Direction.debit,
        description: 'Shop',
        occurredAt: DateTime(2026, 1, 5),
      );
      final rows = await shown();
      final cash = rows.singleWhere((t) => t.merchant == 'Shop');
      final kept = rows.singleWhere((t) => t != cash);
      await database.mergeTransactions([cash.id], into: kept.id);
      expect((await shown()).single.id, kept.id);
      await database.separateTransaction(cash.id);
      expect(await shown(), hasLength(2));
    });
  });

  group('two payments', () {
    final cases = <String, List<_Sms>>{
      'the same wording twice': [(0, bank, debit), (1, bank, debit)],
      'different references': [
        (0, bank, '$debit. UPI Ref 600000000001'),
        (1, 'VM-PHONPE-S', 'Paid Rs 500 to DEMO STORE. UPI Ref 600000000002'),
      ],
      'different balances': [
        (0, bank, '$debit. Avl Bal Rs 1,000'),
        (1, bank, 'Sent Rs.500 From HDFC Bank A/C *1234 To DEMO STORE. Bal Rs 500'),
      ],
      'different shops': [
        (0, bank, debit),
        (1, 'VM-PHONPE-S', 'Paid Rs 500 to OTHER CAFE via UPI'),
      ],
      'different accounts': [
        (0, bank, debit),
        (1, 'VM-ICICIT-S', 'ICICI Bank Acct XX567 debited for Rs 500.00; DEMO STORE credited'),
      ],
      'credit card and account': [
        (0, bank, 'Rs 500 spent on Credit Card XX9876 at DEMO STORE. Avl Lmt Rs 9,000'),
        (0, bank, debit),
      ],
      'an hour apart': [(0, bank, debit), (60, 'VM-PHONPE-S', 'Paid Rs 500 to DEMO STORE via UPI')],
    };
    for (final MapEntry(key: name, value: messages) in cases.entries) {
      test(name, () async => expect(await import(messages), hasLength(2)));
    }

    test('money that the owner receives through an unknown bank stays income', () async {
      final rows = await import([
        (0, 'AD-DEMOBK-S', 'Payment of Rs 500 received from RAVI via UPI'),
      ]);
      expect(rows.single.direction.name, 'credit');
    });

    test('that were each reported twice', () async {
      const app = 'Paid Rs 500 to DEMO STORE via UPI';
      final rows = await import([
        (0, bank, debit),
        (0.5, 'VM-PHONPE-S', app),
        (3, bank, debit),
        (3.5, 'VM-PHONPE-S', app),
      ]);
      expect(rows, hasLength(2));
      expect(rows.map((t) => t.account), everyElement('1234'));
    });
  });
}
