import 'package:expense_tracker/parsing/accounts.dart';
import 'package:expense_tracker/parsing/parsed_transaction.dart';
import 'package:flutter_test/flutter_test.dart';

/// A message [minute] minutes after midnight.
AccountEvent _event(
  int minute, {
  int? id,
  int? duplicateOf,
  int? change = 0,
  int? balance,
  String bank = 'HDFC Bank',
  String? number = '1234',
  AccountType? type = AccountType.savings,
  String? linkedCard,
}) => AccountEvent(
  transactionId: id,
  duplicateOf: duplicateOf,
  changeMinor: change,
  receivedAt: DateTime(2026, 1, 5, 0, minute),
  details: AccountDetails(
    bank: bank,
    number: number,
    type: type,
    linkedCard: linkedCard,
    balanceMinor: balance,
  ),
);

void main() {
  List<Account> find(List<AccountEvent> events, [Map<String, AccountChoices> choices = const {}]) =>
      findAccounts(events, choices).accounts;
  List<String> labels(
    List<AccountEvent> events, [
    Map<String, AccountChoices> choices = const {},
  ]) => [for (final account in find(events, choices)) account.label];

  group('balance', () {
    test('is the newest one, plus later payments', () {
      final balance = find([
        _event(4, id: 4, change: 200),
        _event(3, id: 3, change: -500),
        _event(2, id: 2, change: -100, balance: 5000),
        _event(1, id: 1, change: -900, balance: 5100),
      ]).single.balance!;
      expect(
        (balance.reportedMinor, balance.minor, balance.laterPayments, balance.isEstimated),
        (5000, 4700, 2, true),
      );
    });

    test('is exact right after a report, and unknown without one', () {
      expect(
        find([_event(2, balance: 5000), _event(1, id: 1, change: -100)])
            .single
            .balance!
            .isEstimated,
        isFalse,
      );
      expect(find([_event(1, id: 1, change: -100)]).single.balance, isNull);
    });

    test('does not count a payment twice when two messages report it', () {
      final balance = find([
        _event(2, id: 1, change: -100),
        _event(1, id: 2, duplicateOf: 1, change: -100, balance: 5000),
      ]).single.balance!;
      expect((balance.minor, balance.isEstimated), (5000, false));
    });

    test('ignores failed payments, and is an estimate after one in another currency', () {
      final balance = find([
        _event(3, id: 3, change: null),
        _event(2, id: 2, change: 0),
        _event(1, balance: 5000),
      ]).single.balance!;
      expect((balance.minor, balance.laterPayments), (5000, 1));
    });

    test('of a credit card gives what is owed once the limit is known', () {
      final events = [_event(1, type: AccountType.creditCard, balance: 7500)];
      expect(find(events).single.owedMinor, isNull);
      final card = find(events, const {'HDFC Bank|1234': AccountChoices(creditLimitMinor: 10000)});
      expect(card.single.owedMinor, 2500);
    });
  });

  group('the same account', () {
    test('with 3 and 4 digits', () {
      expect(labels([_event(2, number: '234'), _event(1)]), ['HDFC Bank •• 1234']);
      expect(
        labels([_event(3, number: '234'), _event(2), _event(1, number: '9234')]),
        hasLength(3),
        reason: 'Either could be meant',
      );
      expect(labels([_event(2, bank: 'SBI', number: '234'), _event(1)]), hasLength(2));
    });

    test('from an app that does not name the bank', () {
      expect(labels([_event(2, bank: 'PhonePe'), _event(1)]), ['HDFC Bank •• 1234']);
    });

    test('through its debit card', () {
      final result = findAccounts([
        _event(3, id: 3, number: '9876', change: -100, type: null),
        _event(2, linkedCard: '9876', balance: 5000),
      ], const {});
      expect(result.accounts.single.label, 'HDFC Bank •• 1234');
      expect(result.accounts.single.balance!.minor, 4900);
      expect(result.keyOfTransaction, {3: 'HDFC Bank|1234'});
    });

    test('when the owner merges, and apart again after', () {
      final events = [_event(2, id: 2, number: '9876', change: -100), _event(1, balance: 5000)];
      final merged = find(events, const {
        'HDFC Bank|9876': AccountChoices(name: 'Debit card', mergedInto: 'HDFC Bank|1234'),
      }).single;
      expect((merged.label, merged.balance!.minor), ('HDFC Bank •• 1234', 4900));
      expect(merged.merged, {'HDFC Bank|9876': 'Debit card'});
      expect(find(events), hasLength(2));
    });

    test('merging two into each other does not hang', () {
      final events = [_event(2, number: '9876'), _event(1)];
      expect(
        find(events, const {
          'HDFC Bank|9876': AccountChoices(mergedInto: 'HDFC Bank|1234'),
          'HDFC Bank|1234': AccountChoices(mergedInto: 'HDFC Bank|9876'),
        }),
        hasLength(1),
      );
    });
  });

  test('type is what most messages say, unless the owner chose', () {
    final events = [
      _event(3, type: AccountType.creditCard),
      _event(2, type: AccountType.creditCard),
      _event(1),
    ];
    expect(find(events).single.type, AccountType.creditCard);
    expect(
      find(events, const {'HDFC Bank|1234': AccountChoices(type: AccountType.savings)}).single.type,
      AccountType.savings,
    );
    expect(find([_event(1, type: null)]).single.type, isNull);
  });

  test('choices stay when a longer number turns up', () {
    const choices = {'HDFC Bank|234': AccountChoices(name: 'Salary')};
    expect(labels([_event(1, number: '234')], choices), ['Salary']);
    expect(labels([_event(2), _event(1, number: '234')], choices), ['Salary']);
  });

  test('messages without a number make no account, except for wallets', () {
    expect(labels([_event(1, number: null)]), isEmpty);
    expect(labels([_event(1, bank: 'Paytm Wallet', number: null, type: AccountType.wallet)]), [
      'Paytm Wallet',
    ]);
  });
}
