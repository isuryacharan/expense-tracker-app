import 'package:expense_tracker/parsing/banks.dart';
import 'package:expense_tracker/parsing/parse_transaction.dart';
import 'package:expense_tracker/parsing/parsed_transaction.dart';
import 'package:flutter_test/flutter_test.dart';

typedef _Details = (String?, String?, AccountType?, String?, int?);

_Details _fields(AccountDetails d) => (d.bank, d.number, d.type, d.linkedCard, d.balanceMinor);

void main() {
  const savings = AccountType.savings;
  const creditCard = AccountType.creditCard;
  const wallet = AccountType.wallet;

  group('a transaction tells', () {
    // Sender, message, then bank, number, type, linked debit card and balance in paise.
    final cases = <String, (String, String, _Details)>{
      'savings account with balance': (
        'VM-HDFCBK-S',
        'Rs 500.00 debited from A/c XX1234 on 05-01-26 to DEMO STORE. Avl Bal: Rs.9,500.50',
        ('HDFC Bank', '1234', savings, null, 950050),
      ),
      'no balance': (
        'AX-ICICIT-S',
        'ICICI Bank Acct XX123 debited for Rs 240.00 on 05-Jan-26; DEMO CAFE credited.',
        ('ICICI Bank', '123', savings, null, null),
      ),
      'credit card by its limit': (
        'VM-ICICIT-S',
        'INR 4,321.00 spent on ICICI Bank Card XX9876 on 05-Jan-26 at DEMO SHOP. Avl Lmt: INR 75,000.00',
        ('ICICI Bank', '9876', creditCard, null, 7500000),
      ),
      'credit card by name': (
        'JD-AXISBK-S',
        'Payment of Rs 8,000 received on your Credit Card XX9876 on 05-01-26',
        ('Axis Bank', '9876', creditCard, null, null),
      ),
      'credit card issuer': (
        'VM-SBICRD-S',
        'Rs.640.00 spent on your SBI Card ending 9876 at DEMO on 05/01/26',
        ('SBI Card', '9876', creditCard, null, null),
      ),
      'card of an unknown type': (
        'VM-KOTAKB-S',
        'Rs 640 spent on Card XX9876 at DEMO',
        ('Kotak Bank', '9876', null, null, null),
      ),
      'debit card': (
        'VM-KOTAKB-S',
        'Your Debit Card ending 9876 was used for Rs 640.00 at DEMO. Bal Rs 100',
        ('Kotak Bank', '9876', savings, null, 10000),
      ),
      'debit card with its account': (
        'VM-KOTAKB-S',
        'Rs 640 spent using Debit Card XX9876 linked to A/c XX1234 at DEMO',
        ('Kotak Bank', '1234', savings, '9876', null),
      ),
      'account before its debit card': (
        'VM-KOTAKB-S',
        'Rs 640 debited from A/c XX1234 via Debit Card XX9876 at DEMO',
        ('Kotak Bank', '1234', savings, '9876', null),
      ),
      'card bill from an account': (
        'VM-HDFCBK-S',
        'Rs 8,000 debited from A/c XX1234 towards credit card XX9876 payment. Bal INR 2,000',
        ('HDFC Bank', '1234', savings, null, 200000),
      ),
      'FASTag vehicle': (
        'VM-ICICIT-S',
        'Rs 85.00 deducted from FASTag for vehicle MH12AB4321 at DEMO TOLL. Bal Rs 415',
        ('FASTag', '4321', wallet, null, 41500),
      ),
      'wallet': (
        'VM-PAYTMB-S',
        'Paid Rs.60 to DEMO JUICE from Paytm Wallet. Updated balance Rs 140',
        ('Paytm Wallet', null, wallet, null, 14000),
      ),
      'wallet filled from an account': (
        'VM-PAYTMB-S',
        'Rs 500 added to your Paytm Wallet from A/c XX1234. Updated balance Rs 640',
        ('Paytm Wallet', null, wallet, null, 64000),
      ),
      'an app paying from a bank': (
        'VM-PAYTMB-S',
        'Rs 60 paid from HDFC Bank A/c XX1234 to DEMO via UPI. Ref 600000000001',
        ('HDFC Bank', '1234', savings, null, null),
      ),
      'unknown bank': (
        'AD-DEMOBK-S',
        'Rs 60 debited from A/c XX1234 to shop@okhdfcbank',
        ('DEMOBK', '1234', savings, null, null),
      ),
      'overdrawn': (
        'VM-SBIUPI-S',
        'Rs 60 debited from A/c XX1234. Avl Bal Rs -250.00',
        ('SBI', '1234', savings, null, -25000),
      ),
      'available before total': (
        'VM-CANBNK-S',
        'Rs 60 debited from A/c XX1234. Total Bal: Rs 900.00 CR, Avl Bal: Rs 850.00',
        ('Canara Bank', '1234', savings, null, 85000),
      ),
      'minimum balance is not the balance': (
        'VM-CANBNK-S',
        'Rs 60 debited from A/c XX1234 as charge. Minimum balance Rs 5,000',
        ('Canara Bank', '1234', savings, null, null),
      ),
      'dates and numbers are not the balance': (
        'VM-CANBNK-S',
        'Rs 60 debited from A/c XX1234. Bal as on 05-01-26 is Rs 940.00',
        ('Canara Bank', '1234', savings, null, 94000),
      ),
      'only the other person\'s account': (
        'VM-CANBNK-S',
        'Rs 60 sent to A/c XX5678 via IMPS. Ref 600000000001',
        ('Canara Bank', null, null, null, null),
      ),
      'the other person\'s account first': (
        'VM-CANBNK-S',
        'Rs 60 sent to A/c XX5678 from A/c XX1234',
        ('Canara Bank', '1234', savings, null, null),
      ),
      'money from another account': (
        'VM-CANBNK-S',
        'Rs 60 received from DEMO PERSON A/c XX5678. Ref 600000000001',
        ('Canara Bank', null, null, null, null),
      ),
      'money from a person into the account': (
        'VM-CANBNK-S',
        'Rs 60 received from DEMO PERSON in A/c XX1234',
        ('Canara Bank', '1234', savings, null, null),
      ),
      'declined for balance': (
        'VM-CANBNK-S',
        'Txn on A/c XX1234 declined due to insufficient balance. Amount Rs 900',
        ('Canara Bank', '1234', savings, null, null),
      ),
    };
    for (final MapEntry(key: name, value: (sender, body, expected)) in cases.entries) {
      test(name, () {
        final parsed = parseTransaction(
          sender: sender,
          body: body,
          receivedAt: DateTime(2026, 1, 5),
        );
        expect(_fields(parsed!.accountDetails), expected);
      });
    }
  });

  group('balance messages', () {
    _Details? read(String body, [String sender = 'VM-HDFCBK-S']) {
      final details = parseBalance(sender: sender, body: body);
      return details == null ? null : _fields(details);
    }

    test('are read', () {
      expect(read('Available balance in A/c XX1234 is Rs 10,000.00 as on 01-01-26'), (
        'HDFC Bank',
        '1234',
        savings,
        null,
        1000000,
      ));
      expect(read('Avl limit on your Credit Card XX9876 is Rs 75,000'), (
        'HDFC Bank',
        '9876',
        creditCard,
        null,
        7500000,
      ));
      expect(read('FASTag balance for vehicle MH12AB4321 is Rs 415.00'), (
        'FASTag',
        '4321',
        wallet,
        null,
        41500,
      ));
    });

    test('ignore everything else', () {
      for (final body in [
        'Rs 500 debited from A/c XX1234. Avl Bal Rs 100', // A transaction.
        '123456 is your OTP. Balance in A/c XX1234 is Rs 100',
        'Maintain minimum balance of Rs 10,000 in A/c XX1234',
        'Exclusive offer: balance transfer of Rs 50,000 on Card XX9876. Apply now',
        'Card XX9876 statement: Total amount due Rs 12,000, due date 20-01-26',
        'Your data balance is 1 GB',
        'Balance is Rs 100',
      ]) {
        expect(read(body), isNull, reason: body);
      }
      expect(read('Balance in A/c XX1234 is Rs 100', '+919800000000'), isNull);
    });
  });

  test('banks', () {
    expect(bankOfSender('VM-SBIINB-S'), 'SBI');
    expect(bankOfSender('AD-ATMSBI'), 'SBI');
    expect(bankOfSender('AD-DEMOBK-S'), isNull);
    expect(bankInText('Paid to a@okaxis from State Bank of India'), 'SBI');
  });
}
