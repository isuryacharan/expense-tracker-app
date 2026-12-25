import 'package:drift/drift.dart' show Value;

import 'dart:convert';
import 'dart:io';

import 'package:expense_tracker/data/app_database.dart';
import 'package:expense_tracker/data/encrypted_database.dart';
import 'package:expense_tracker/parsing/parsed_transaction.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' show sqlite3;

void main() {
  late Directory folder;
  late File file;
  final key = createDatabaseKey();

  setUp(() async {
    folder = Directory.systemTemp.createTempSync('expense_tracker_test');
    file = File('${folder.path}/test.db');
    final database = AppDatabase(encryptedExecutor(file, key));
    await database.saveSmsTransactions([
      TransactionsCompanion.insert(
        amountMinor: 50000,
        currency: 'INR',
        direction: Direction.debit,
        kind: TransactionKind.payment,
        occurredAt: DateTime(2026, 1, 5),
        receivedAt: DateTime(2026, 1, 5),
        needsReview: false,
        source: TransactionSource.sms,
      ).copyWith(merchant: const Value('SECRETMERCHANT')),
    ]);
    await database.close();
  });
  tearDown(() => folder.deleteSync(recursive: true));

  test('opens again with the right key', () async {
    final database = AppDatabase(encryptedExecutor(file, key));
    addTearDown(database.close);
    expect((await database.watchTransactions().first).single.merchant, 'SECRETMERCHANT');
  });

  test('cannot be read without the key', () async {
    for (final part in folder.listSync().whereType<File>()) {
      final text = latin1.decode(part.readAsBytesSync());
      expect(text, isNot(contains('SECRETMERCHANT')));
      expect(text, isNot(contains('SQLite format')));
    }

    final withoutKey = sqlite3.open(file.path);
    expect(() => withoutKey.select('SELECT * FROM transactions'), throwsA(anything));
    withoutKey.close();

    final wrongKey = AppDatabase(encryptedExecutor(file, createDatabaseKey()));
    await expectLater(wrongKey.watchTransactions().first, throwsA(anything));
    await wrongKey.close();
  });

  test('keys are random and 256 bits long', () {
    expect(createDatabaseKey(), matches(RegExp(r'^[0-9a-f]{64}$')));
    expect(createDatabaseKey(), isNot(createDatabaseKey()));
  });
}
