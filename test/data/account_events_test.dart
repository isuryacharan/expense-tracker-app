import 'package:drift/native.dart';
import 'package:expense_tracker/data/app_database.dart';
import 'package:expense_tracker/data/sms_importer.dart';
import 'package:expense_tracker/features/accounts/account_events.dart';
import 'package:expense_tracker/parsing/accounts.dart';
import 'package:expense_tracker/sms/sms_message.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_sms_reader.dart';

void main() {
  /// Imports messages that arrived in one second, oldest first, and returns the balance.
  Future<AccountBalance> balanceAfter(List<String> bodies) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final messages = [
      for (final (index, body) in bodies.indexed)
        SmsMessage(
          id: '${index + 9}', // From 9 to 10, so that sorting as text would be wrong.
          sender: 'AD-DEMOBK-S',
          body: body,
          receivedAt: DateTime(2026, 1, 5),
        ),
    ];
    final reader = FakeSmsReader()..inbox = messages.reversed.toList();
    await SmsImporter(reader, database).import();
    final events = accountEvents(
      await database.watchTransactions().first,
      await database.watchDuplicates().first,
      await database.watchBalanceReports().first,
    );
    return findAccounts(events, const {}).accounts.single.balance!;
  }

  const report = 'Rs 5 debited from A/c XX1234 to DEMO ONE. Avl Bal Rs 1,000';
  const payment = 'Rs 40 debited from A/c XX1234 to DEMO TWO';

  test('messages from the same second count in the order they arrived', () async {
    expect((await balanceAfter([report, payment])).minor, 96000);
    expect((await balanceAfter([payment, report])).minor, 100000);
    expect(
      (await balanceAfter([report, 'Rs 40 debited from A/c XX1234 to DEMO TWO. Avl Bal Rs 960']))
          .reportedMinor,
      96000,
    );
    expect(
      (await balanceAfter(['Available balance in A/c XX1234 is Rs 1,000', payment])).minor,
      96000,
    );
  });
}
