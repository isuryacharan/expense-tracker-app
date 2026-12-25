import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:expense_tracker/data/app_database.dart';
import 'package:expense_tracker/data/encrypted_database.dart';
import 'package:expense_tracker/data/sms_importer.dart';
import 'package:expense_tracker/parsing/categorise.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' show sqlite3;

import '../support/fake_sms_reader.dart';

/// The tables exactly as version 1 created them.
const _version1 = '''
CREATE TABLE "transactions" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "amount_minor" INTEGER NOT NULL, "currency" TEXT NOT NULL, "direction" TEXT NOT NULL, "kind" TEXT NOT NULL, "merchant" TEXT NULL, "account" TEXT NULL, "reference" TEXT NULL, "occurred_at" INTEGER NOT NULL, "needs_review" INTEGER NOT NULL CHECK ("needs_review" IN (0, 1)), "source" TEXT NOT NULL, "sms_id" TEXT NULL, "sender" TEXT NULL, "received_at" INTEGER NOT NULL, "template" TEXT NULL, "duplicate_of" INTEGER NULL, "related_to" INTEGER NULL, "is_self_transfer" INTEGER NOT NULL DEFAULT 0 CHECK ("is_self_transfer" IN (0, 1)), UNIQUE ("sms_id", "received_at"));
CREATE TABLE "import_states" ("id" INTEGER NOT NULL DEFAULT 0, "imported_up_to" INTEGER NOT NULL, "parser_version" INTEGER NOT NULL, PRIMARY KEY ("id"));
PRAGMA user_version = 1;
''';

/// What version 2 added.
const _version2 = '''
ALTER TABLE "transactions" ADD COLUMN "own_category" TEXT NULL;
ALTER TABLE "transactions" ADD COLUMN "wording_category" TEXT NULL;
CREATE TABLE "merchant_categories" ("merchant" TEXT NOT NULL, "category" TEXT NOT NULL, PRIMARY KEY ("merchant"));
PRAGMA user_version = 2;
''';

void main() {
  test('version 2 cash entries and category choices survive the upgrade', () async {
    final folder = Directory.systemTemp.createTempSync('expense_tracker_test');
    addTearDown(() => folder.deleteSync(recursive: true));
    final file = File('${folder.path}/test.db');
    final key = createDatabaseKey();
    sqlite3.open(file.path)
      ..execute("PRAGMA key = '$key'")
      ..execute(_version1)
      ..execute(_version2)
      ..execute(
        'INSERT INTO transactions (id, amount_minor, currency, direction, kind, merchant, '
        'occurred_at, needs_review, source, received_at, own_category) VALUES '
        "(8, 4950, 'INR', 'debit', 'payment', 'Pens', 1767000000, 0, 'manual', 1767000000, "
        "'education')",
      )
      ..execute("INSERT INTO merchant_categories VALUES ('demo', 'food')")
      ..close();

    final database = AppDatabase(encryptedExecutor(file, key));
    addTearDown(database.close);
    final sms = fakeSms(0, 'Rs 85.00 debited from A/c XX1234. Avl Bal Rs 900');
    await SmsImporter(FakeSmsReader()..inbox = [sms], database).import();

    final rows = await database.watchTransactions().first;
    final cash = rows.singleWhere((t) => t.id == 8);
    expect((cash.merchant, cash.amountMinor, cash.ownCategory), ('Pens', 4950, Category.education));
    expect(await database.watchMerchantCategories().first, {'demo': Category.food});
    expect(rows.singleWhere((t) => t.id != 8).balanceMinor, 90000);
    await database.saveAccountSettings(
      'DEMOBK|1234',
      const AccountSettingsCompanion(isHidden: Value(true)),
    );
    expect((await database.watchAccountChoices().first)['DEMOBK|1234']!.isHidden, isTrue);
  });

  test('version 1 data survives the upgrade in an encrypted file', () async {
    final folder = Directory.systemTemp.createTempSync('expense_tracker_test');
    addTearDown(() => folder.deleteSync(recursive: true));
    final file = File('${folder.path}/test.db');
    final key = createDatabaseKey();

    final sms = fakeSms(0, 'Rs 85.00 deducted from FASTag for vehicle MH12AB1234');
    final smsSeconds = sms.receivedAt.millisecondsSinceEpoch ~/ 1000;
    const columns =
        'id, amount_minor, currency, direction, kind, merchant, occurred_at, '
        'needs_review, source, sms_id, sender, received_at';
    sqlite3.open(file.path)
      ..execute("PRAGMA key = '$key'")
      ..execute(_version1)
      ..execute(
        'INSERT INTO transactions ($columns) VALUES '
        "(7, 8500, 'INR', 'debit', 'payment', NULL, $smsSeconds, 0, 'sms', '0', 'AD', $smsSeconds), "
        "(8, 4950, 'INR', 'debit', 'payment', 'Pens', 1767000000, 0, 'manual', NULL, NULL, 1767000000), "
        "(9, 100, 'INR', 'debit', 'payment', 'Old', 1766000000, 0, 'sms', '5', 'AD', 1766000000)",
      )
      ..execute('INSERT INTO import_states VALUES (0, $smsSeconds, 1)')
      ..close();

    final database = AppDatabase(encryptedExecutor(file, key));
    addTearDown(database.close);
    Future<Map<int, SavedTransaction>> saved() async => {
      for (final t in await database.watchTransactions().first) t.id: t,
    };

    var rows = await saved();
    expect(rows.keys, unorderedEquals([7, 8, 9]));
    expect((rows[8]!.merchant, rows[8]!.amountMinor), ('Pens', 4950));
    expect(rows.values.map((t) => t.ownCategory), everyElement(isNull));

    await database.setOwnCategory(8, Category.education);
    await database.setMerchantCategory('old', Category.other);

    // The new parser version reads the inbox again. Message 5 was deleted from it since.
    final reader = FakeSmsReader()..inbox = [sms];
    await SmsImporter(reader, database).import();
    rows = await saved();
    expect(rows.keys, unorderedEquals([7, 8, 9]));
    expect(rows[7]!.wordingCategory, Category.transport);
    expect(rows[8]!.ownCategory, Category.education);
    expect(await database.watchMerchantCategories().first, {'old': Category.other});
  });
}
