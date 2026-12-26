import 'package:expense_tracker/parsing/parse_transaction.dart';
import 'package:expense_tracker/parsing/parsed_transaction.dart';
import 'package:flutter_test/flutter_test.dart';

// Every message here is invented.

final _received = DateTime(2026, 1, 5, 15, 4);

ParsedTransaction? _parse(String body, {String sender = 'AD-DEMOBK-S'}) =>
    parseTransaction(sender: sender, body: body, receivedAt: _received);

void main() {
  test('a payment without a verb is clear', () {
    expect(_parse('Txn Rs.60.00 On DEMO Bank Card 1234 At DEMO SHOP')!.needsReview, isFalse);
  });

  const debit = Direction.debit;
  const credit = Direction.credit;
  const payment = TransactionKind.payment;

  // body, paise, direction, kind, merchant, account, reference
  final cases = <(String, int, Direction, TransactionKind, String?, String?, String?)>[
    (
      'Txn Rs.349.00 On HDFC Bank Card 1234 At DEMO SHOP by UPI 600000000005 On 05-01 Not You? '
          'Call 18000000000/SMS BLOCK CC 1234 to 7000000000',
      34900,
      debit,
      payment,
      'DEMO SHOP',
      '1234',
      '600000000005',
    ),
    (
      'Txn Rs.60.00 On HDFC Bank Card 1234 At demo.shop@demobank by UPI 600000000006 On 05-01',
      6000,
      debit,
      payment,
      'demo.shop@demobank',
      '1234',
      '600000000006',
    ),
    (
      'UPI txn Rs 500 credited to A/c XX1234 from DEMO PERSON',
      50000,
      credit,
      payment,
      'DEMO PERSON',
      '1234',
      null,
    ),
    (
      'Sent Rs.500.00 From HDFC Bank A/C *1234 To DEMO STORE On 05/01/26 Ref 600000000001 '
          'Not You? Call 18000000000/SMS BLOCK UPI to 7000000000',
      50000,
      debit,
      payment,
      'DEMO STORE',
      '1234',
      '600000000001',
    ),
    (
      'Rs.1,250.50 debited from A/c XX1234 on 05-01-26 to DEMO STORE. Not you? Call 18000000000',
      125050,
      debit,
      payment,
      'DEMO STORE',
      '1234',
      null,
    ),
    (
      'ICICI Bank Acct XX123 debited for Rs 240.00 on 05-Jan-26; DEMO CAFE credited. '
          'UPI:600000000002. Call 18000000000 for dispute.',
      24000,
      debit,
      payment,
      'DEMO CAFE',
      '123',
      '600000000002',
    ),
    (
      'Dear UPI user A/C X1234 debited by 250.0 on date 05Jan26 trf to DEMO PERSON '
          'Refno 600000000003. If not u? call 18000000000. -SBI',
      25000,
      debit,
      payment,
      'DEMO PERSON',
      '1234',
      '600000000003',
    ),
    (
      'Rs 99 debited from a/c **1234 on 05-01-26 to VPA demo.store@okbank '
          '(UPI Ref No 600000000004). Not you? Call 18000000000',
      9900,
      debit,
      payment,
      'demo.store@okbank',
      '1234',
      '600000000004',
    ),
    (
      'INR 340.00 debited A/c no. XX4321 05-01-26 13:20:11 UPI/P2M/600000000005/DEMO MART '
          'Not you? SMS BLOCKUPI',
      34000,
      debit,
      payment,
      'DEMO MART',
      '4321',
      '600000000005',
    ),
    (
      'INR 4,321.00 spent on ICICI Bank Card XX9876 on 05-Jan-26 at DEMO ELECTRONICS. '
          'Avl Lmt: INR 75,000.00. To dispute, call 18000000000',
      432100,
      debit,
      payment,
      'DEMO ELECTRONICS',
      '9876',
      null,
    ),
    (
      'Rs 85.00 deducted from FASTag for vehicle MH12AB1234 at DEMO TOLL PLAZA. Bal Rs 415',
      8500,
      debit,
      payment,
      'DEMO TOLL PLAZA',
      '1234',
      null,
    ),
    (
      'Paid Rs.60 to DEMO JUICE from Paytm Wallet. Updated balance Rs 140',
      6000,
      debit,
      payment,
      'DEMO JUICE',
      null,
      null,
    ),
    (
      'INR 2000 withdrawn from A/c no. XX4321 at DEMO ATM on 05-01-26. Avl Bal INR 9,000',
      200000,
      debit,
      TransactionKind.cashWithdrawal,
      'DEMO ATM',
      '4321',
      null,
    ),
    (
      'Your A/c XX1234 is credited with Rs 50,000.00 on 05-01-26 by DEMO EMPLOYER. '
          'NEFT Ref DEMOB26005000001',
      5000000,
      credit,
      payment,
      'DEMO EMPLOYER',
      '1234',
      'DEMOB26005000001',
    ),
    (
      'Received Rs 700 in your A/c XX1234 from friend@okbank on 05-01-26. UPI Ref 600000000006',
      70000,
      credit,
      payment,
      'friend@okbank',
      '1234',
      '600000000006',
    ),
    (
      'Rs 900 transferred from A/c XX1111 credited to your A/c XX2222 on 05-01-26',
      90000,
      credit,
      payment,
      null,
      '2222',
      null,
    ),
    (
      'NEFT txn with reference number DEMO600000000007 for Rs 5,000.00 has been credited to the '
          'beneficiary account on 05-01-26',
      500000,
      debit,
      payment,
      null,
      null,
      'DEMO600000000007',
    ),
    (
      'Refund of Rs 1,299.00 from DEMO SHOP credited to your Card XX9876 on 05-01-26',
      129900,
      credit,
      TransactionKind.refund,
      'DEMO SHOP',
      '9876',
      null,
    ),
    (
      'Your UPI txn of Rs 500 from A/c XX1234 has been reversed. Ref 600000000008',
      50000,
      credit,
      TransactionKind.reversal,
      null,
      '1234',
      '600000000008',
    ),
    (
      'Txn of Rs 1,500 on Card XX9876 at DEMO STORE declined due to insufficient balance',
      150000,
      debit,
      TransactionKind.failed,
      'DEMO STORE',
      '9876',
      null,
    ),
    (
      'Your payment of Rs 300 to DEMO STORE failed. If debited, it will be refunded in 3 days. '
          'UPI Ref 600000000009',
      30000,
      debit,
      TransactionKind.failed,
      'DEMO STORE',
      null,
      '600000000009',
    ),
    (
      'Payment of Rs 8,000.00 received on your ICICI Bank Credit Card XX9876 on 05-JAN-26',
      800000,
      credit,
      TransactionKind.transfer,
      null,
      '9876',
      null,
    ),
    (
      'Rs 8,000 debited from A/c XX1234 on 05-01-26 towards credit card payment',
      800000,
      debit,
      TransactionKind.transfer,
      null,
      '1234',
      null,
    ),
    (
      'Rs 500 added to your Paytm Wallet. Updated balance Rs 640',
      50000,
      credit,
      TransactionKind.transfer,
      null,
      null,
      null,
    ),
  ];

  for (final (body, paise, direction, kind, merchant, account, reference) in cases) {
    test(body, () {
      final result = _parse(body)!;
      expect(result.amountMinor, paise);
      expect(result.currency, 'INR');
      expect(result.direction, direction);
      expect(result.kind, kind);
      expect(result.merchant, merchant);
      expect(result.account, account);
      expect(result.reference, reference);
      expect(result.occurredAt, _received);
      expect(result.needsReview, isFalse);
    });
  }

  test('ignores OTPs and personal messages', () {
    expect(_parse('OTP is 654321 for txn of Rs 1,200.00 at DEMO STORE on Card XX9876'), isNull);
    expect(_parse('I paid Rs 500 to your account by UPI', sender: '+919999900000'), isNull);
  });

  test('keeps foreign currencies', () {
    final result = _parse('USD 12.99 spent on Card XX9876 at DEMO APPS. Avl limit INR 70,000')!;
    expect((result.amountMinor, result.currency), (1299, 'USD'));
    expect(result.needsReview, isFalse);
  });

  test('handles amount formats exactly', () {
    int paise(String amount) => _parse('$amount debited from A/c XX1234')!.amountMinor;
    expect(paise('Rs.1'), 100);
    expect(paise('₹1,23,456.7'), 12345670);
    expect(paise('INR 0.29'), 29);
    expect(paise('Rs. 500/-'), 50000);
    expect(paise('450 rupees'), 45000);
  });

  group('needs review', () {
    test('when two amounts could be the transaction', () {
      final result = _parse('Rs 500 debited from A/c XX1234 for DEMO STORE order of Rs 650')!;
      expect(result.amountMinor, 50000);
      expect(result.needsReview, isTrue);
    });
    test('when the direction is a guess', () {
      expect(_parse('Txn of Rs 500 on A/c XX1234 successful')!.needsReview, isTrue);
    });
  });

  group('date', () {
    DateTime date(String text) =>
        _parse('Rs 500 debited from A/c XX1234 on $text to DEMO')!.occurredAt;
    test('uses an earlier date from the message', () {
      for (final text in ['03-01-26', '03/01/2026', '3 Jan 2026', '03Jan26', '2026-01-03']) {
        expect(date(text), DateTime(2026, 1, 3), reason: text);
      }
    });
    test('ignores dates that are impossible, old or in the future', () {
      for (final text in ['31-02-26', '05-01-20', '05-02-26']) {
        expect(date(text), _received, reason: text);
      }
    });
  });
}
