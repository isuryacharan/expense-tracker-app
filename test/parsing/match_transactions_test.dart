import 'package:expense_tracker/parsing/match_transactions.dart';
import 'package:expense_tracker/parsing/parsed_transaction.dart';
import 'package:flutter_test/flutter_test.dart';

const _debit = Direction.debit;
const _credit = Direction.credit;

MatchCandidate _tx(
  int id, {
  int amount = 50000,
  Direction direction = _debit,
  TransactionKind kind = TransactionKind.payment,
  String? merchant,
  String? account = '1234',
  String? reference,
  Duration after = Duration.zero,
  String? template,
}) => MatchCandidate(
  id: id,
  amountMinor: amount,
  currency: 'INR',
  direction: direction,
  kind: kind,
  merchant: merchant,
  account: account,
  reference: reference,
  receivedAt: DateTime(2026, 1, 5, 12).add(after),
  template: template ?? 'template-$id',
);

/// Matches as id: (duplicateOf, relatedTo, isSelfTransfer).
Map<int, (int?, int?, bool)> _match(List<MatchCandidate> transactions) =>
    matchTransactions(transactions)
        .map((id, m) => MapEntry(id, (m.duplicateOf, m.relatedTo, m.isSelfTransfer)));

void main() {
  const minute = Duration(minutes: 1);
  const day = Duration(days: 1);

  group('duplicates', () {
    test('same reference, keeping the message with more detail', () {
      expect(
        _match([_tx(1, reference: 'R1'), _tx(2, reference: 'R1', merchant: 'DEMO', after: day)]),
        {1: (2, null, false)},
      );
    });
    test('no reference, but same account and a different alert within 10 minutes', () {
      expect(_match([_tx(1), _tx(2, after: minute)]), {2: (1, null, false)});
      expect(_match([_tx(1), _tx(2, account: '234', after: minute)]), {2: (1, null, false)});
    });
    test('three alerts for one payment', () {
      expect(
        _match([
          _tx(1, reference: 'R1', merchant: 'DEMO'),
          _tx(2, after: minute),
          _tx(3, reference: 'R1', account: null, after: minute * 2),
        ]),
        {2: (1, null, false), 3: (1, null, false)},
      );
    });
    test('keeps separate payments apart', () {
      final other = {
        'different references': _tx(2, reference: 'R2'),
        'same alert wording': _tx(2, template: 'template-1'),
        'different merchants': _tx(2, merchant: 'OTHER'),
        'different accounts': _tx(2, account: '9999'),
        'unknown account': _tx(2, account: null),
        'too far apart': _tx(2, after: minute * 11),
        'different amounts': _tx(2, amount: 50001),
        'one failed': _tx(2, kind: TransactionKind.failed),
      };
      other.forEach((reason, second) {
        final first = _tx(
          1,
          merchant: 'DEMO',
          reference: reason == 'different references' ? 'R1' : null,
        );
        expect(_match([first, second]), isEmpty, reason: reason);
      });
    });
  });

  group('refunds', () {
    MatchCandidate refund({String? merchant, String? reference, String? account = '1234'}) => _tx(
      9,
      direction: _credit,
      kind: TransactionKind.refund,
      merchant: merchant,
      reference: reference,
      account: account,
      after: day * 5,
    );

    test('links to the payment by reference', () {
      expect(_match([_tx(1, reference: 'R1'), _tx(2, reference: 'R2'), refund(reference: 'R2')]), {
        9: (null, 2, false),
      });
    });
    test('links to the only payment to that merchant', () {
      expect(
        _match([
          _tx(1, merchant: 'Demo Shop'),
          _tx(2, merchant: 'OTHER', after: day),
          refund(merchant: 'DEMO SHOP'),
        ]),
        {9: (null, 1, false)},
      );
    });
    test('stays unlinked when unclear', () {
      expect(_match([_tx(1), _tx(2, after: day), refund()]), isEmpty);
      expect(_match([_tx(1, account: '9999'), refund()]), isEmpty);
      expect(_match([_tx(1, amount: 60000), refund()]), isEmpty);
    });
    test('never links to a later payment', () {
      expect(_match([refund(), _tx(1, after: day * 6)]), isEmpty);
    });
  });

  group('self-transfers', () {
    final pair = {1: (null, 2, true), 2: (null, 1, true)};

    test('same reference in both accounts', () {
      expect(
        _match([
          _tx(1, reference: 'R1'),
          _tx(2, direction: _credit, account: '9999', reference: 'R1', after: day),
        ]),
        pair,
      );
    });
    test('two known accounts within 30 minutes', () {
      expect(
        _match([_tx(1), _tx(2, direction: _credit, account: '9999', after: minute * 5)]),
        pair,
      );
    });
    test('card bill that arrives two days later', () {
      expect(
        _match([
          _tx(1),
          _tx(
            2,
            direction: _credit,
            kind: TransactionKind.transfer,
            account: '9876',
            after: day * 2,
          ),
        ]),
        pair,
      );
    });
    test('leaves unrelated money alone', () {
      final credits = {
        'an hour later': _tx(2, direction: _credit, account: '9999', after: minute * 60),
        'same account': _tx(2, direction: _credit, after: minute),
        'unknown account': _tx(2, direction: _credit, account: null, after: minute),
        'failed credit': _tx(
          2,
          direction: _credit,
          kind: TransactionKind.failed,
          account: '9999',
          after: minute,
        ),
      };
      credits.forEach((reason, credit) {
        expect(_match([_tx(1), credit]), isEmpty, reason: reason);
      });
    });
    test('stays unlinked when two debits could be the other half', () {
      expect(
        _match([
          _tx(1, reference: 'R1'),
          _tx(2, reference: 'R2'),
          _tx(3, direction: _credit, account: '9999', after: minute),
        ]),
        isEmpty,
      );
    });
  });

  test('messageTemplate ignores numbers but not wording', () {
    final first = messageTemplate('Rs 20 debited at DEMO TEA. Bal Rs 980');
    expect(messageTemplate('Rs 20 debited at DEMO TEA. Bal Rs 960'), first);
    expect(messageTemplate('Rs 20 spent at DEMO TEA'), isNot(first));
  });
}
