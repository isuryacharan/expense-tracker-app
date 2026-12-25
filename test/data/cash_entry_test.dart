import 'package:drift/native.dart';
import 'package:expense_tracker/data/app_database.dart';
import 'package:expense_tracker/data/sms_importer.dart';
import 'package:expense_tracker/parsing/parse_transaction.dart';
import 'package:expense_tracker/parsing/parsed_transaction.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_sms_reader.dart';

void main() {
  late AppDatabase database;
  setUp(() => database = AppDatabase(NativeDatabase.memory()));
  tearDown(() => database.close());

  Future<List<SavedTransaction>> saved() => database.watchTransactions().first;
  Future<void> add(int amount, {int? id}) => database.saveCashEntry(
    id: id,
    amountMinor: amount,
    direction: Direction.debit,
    description: 'Tea',
    occurredAt: fakeDebit(0).receivedAt,
  );

  test('adds, changes and deletes an entry', () async {
    await add(2000);
    final entry = (await saved()).single;
    expect((entry.source, entry.merchant), (TransactionSource.manual, 'Tea'));

    await add(2500, id: entry.id);
    expect((await saved()).single.amountMinor, 2500);

    await database.deleteCashEntry(entry.id);
    expect(await saved(), isEmpty);
  });

  test('cannot change or delete an SMS transaction', () async {
    final reader = FakeSmsReader()..inbox = [fakeDebit(0)];
    await SmsImporter(reader, database).import();
    final id = (await saved()).single.id;
    await add(9900, id: id);
    await database.deleteCashEntry(id);
    expect((await saved()).single.amountMinor, 100);
  });

  test('is never matched, and survives a new parser version', () async {
    await add(50000);
    final reader = FakeSmsReader()
      ..inbox = [fakeSms(1, 'Rs 500 added to your Paytm Wallet. Updated balance Rs 640')];
    await SmsImporter(reader, database).import();
    await database.saveImportState(importedUpTo: DateTime(2026), parserVersion: parserVersion - 1);
    await SmsImporter(reader, database).import();

    final rows = await saved();
    expect(rows, hasLength(2));
    expect(rows.map((t) => (t.relatedTo, t.isSelfTransfer)), everyElement((null, false)));
  });

  test('parseTypedAmount', () {
    const valid = {'50': 5000, '49.5': 4950, '0.05': 5, '.5': 50, '1,250.75': 125075, '7.': 700};
    valid.forEach((input, paise) => expect(parseTypedAmount(input), paise, reason: input));
    for (final input in ['', '0', '0.00', '.', '1.234', '1.2.3', '-5', '9999999999', 'ten']) {
      expect(parseTypedAmount(input), isNull, reason: input);
    }
  });
}
