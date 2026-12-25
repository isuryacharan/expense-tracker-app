import 'package:drift/native.dart';
import 'package:expense_tracker/data/app_database.dart';
import 'package:expense_tracker/data/sms_importer.dart';
import 'package:expense_tracker/parsing/categorise.dart';
import 'package:expense_tracker/parsing/parse_transaction.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_sms_reader.dart';

void main() {
  test('choices replace each other and survive a full import', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final importer = SmsImporter(FakeSmsReader()..inbox = [fakeDebit(0), fakeDebit(1)], database);
    Future<List<Category?>> own() async => [
      for (final t in await database.watchTransactions().first) t.ownCategory,
    ];

    await importer.import();
    final [first, second] = await database.watchTransactions().first;
    await database.setOwnCategory(first.id, Category.food);
    await database.setOwnCategory(second.id, Category.health);
    await database.saveImportState(importedUpTo: DateTime(2026), parserVersion: parserVersion - 1);
    await importer.import();
    expect(await own(), [Category.food, Category.health]);

    await database.setMerchantCategory('demo', Category.home);
    await database.setMerchantCategory('demo', Category.other, transactionId: first.id);
    expect(await own(), [null, Category.health]);
    expect(await database.watchMerchantCategories().first, {'demo': Category.other});
  });

  test('choosing for a merchant does not load every transaction again', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await SmsImporter(FakeSmsReader()..inbox = [fakeDebit(0)], database).import();
    var loads = 0;
    final subscription = database.watchTransactions().listen((_) => loads++);
    addTearDown(subscription.cancel);
    await pumpEventQueue();
    await database.setMerchantCategory('demo', Category.food, transactionId: 1);
    await pumpEventQueue();
    expect(loads, 1);
  });
}
