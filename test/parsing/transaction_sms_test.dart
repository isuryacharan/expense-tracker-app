import 'package:expense_tracker/parsing/transaction_sms.dart';
import 'package:flutter_test/flutter_test.dart';

// Every message here is invented. Never paste a real one.
typedef Case = (String name, String sender, String body);

const transactions = <Case>[
  // Banks
  (
    'bank debit',
    'AD-HDFCBK-S',
    'Rs.1,250.00 debited from A/c XX1234 on 05-01-26 to DEMO STORE. Not you? Call 18000000000',
  ),
  (
    'salary credit',
    'VM-ICICIB-S',
    'Dear Customer, Acct XX123 is credited with Rs 50,000.00 on 01-Jan-26 from DEMO EMPLOYER. NEFT Ref ABCD000123456',
  ),
  (
    'ATM withdrawal',
    'AX-AXISBK-S',
    'INR 2000 withdrawn from A/c no. XX4321 at DEMO ATM on 03-01-26. Avl Bal INR 10,000.00',
  ),
  (
    'unknown small bank',
    'JD-DEMOCO-S',
    'Your account no. XXXX5678 has been debited by INR 300.00 towards SMS charges',
  ),
  (
    'bank alert with OTP advice',
    'VK-SBIINB-S',
    'Rs 750 debited from A/c XX1234 on 04-01-2026. Never share your OTP or PIN with anyone.',
  ),
  (
    'advice joined by a comma',
    'VK-DEMOBK-S',
    'INR 750 debited from A/c XX1234 on 04-01-2026, do not share OTP with anyone',
  ),
  (
    'auto-debit that happened',
    'AD-HDFCBK-S',
    'EMI of Rs 2,000 due on 05-Jan has been debited from A/c XX1234',
  ),
  (
    'cheque bounce',
    'AD-DEMOBK-S',
    'Cheque 000123 for Rs 5000 returned unpaid in A/c XX1234: insufficient funds',
  ),
  // Cards
  (
    'card spend',
    'AD-HDFCBK-S',
    'Rs.499 spent on Credit Card XX9876 at DEMO CAFE on 02-01-26. Avl limit Rs 75,000',
  ),
  (
    'card spend in dollars',
    'VM-ICICIB-S',
    'USD 12.50 spent on ICICI Bank Card XX9876 on 02-Jan-26 at DEMO CLOUD',
  ),
  ('card used', 'AD-DEMOCD-S', 'Your Debit Card ending 9876 was used for Rs 640.00 at DEMO FUEL'),
  (
    'card payment received',
    'AD-DEMOCD-S',
    'Payment of Rs 5,000 received on your Credit Card ending with 9876. Thank you',
  ),
  (
    'declined card',
    'AD-DEMOCD-S',
    'Your transaction of Rs 900 on Card XX9876 was declined due to insufficient limit',
  ),
  ('refund', 'AD-DEMOCD-S', 'Refund of Rs 350.00 from DEMO SHOP credited to your Card XX9876'),
  (
    'spend with an offer at the end',
    'AD-DEMOCD-S',
    'Rs 8,000 spent on Card XX9876 at DEMO MART. Convert to EMI with exclusive offers: demo.example',
  ),
  (
    'card payment without a verb',
    'AD-HDFCBK-S',
    'Txn Rs.349.00 On HDFC Bank Card 1234 At DEMO SHOP by UPI 600000000005 On 05-01 Not You?',
  ),
  // UPI
  (
    'UPI without a currency',
    'VK-SBIUPI-S',
    'Dear UPI user A/C X1234 debited by 250.0 on date 01Jan26 trf to DEMO PERSON Refno 600000000001',
  ),
  (
    'UPI sent',
    'AD-HDFCBK-S',
    'Sent Rs.90.00 From HDFC Bank A/C x1234 To DEMO TEA On 06/01/26 Ref 600000000002',
  ),
  (
    'UPI received',
    'VK-DEMOBK-S',
    'Rs 1500 received from demo@upi in A/c *1234. UPI Ref 600000000003',
  ),
  (
    'UPI failed',
    'VK-DEMOBK-S',
    'UPI payment of Rs 200 to demo@upi failed. Any debited amount will be reversed',
  ),
  (
    'UPI reversal',
    'VK-DEMOBK-S',
    'Rs 200 reversed to your account for failed UPI txn 600000000004',
  ),
  ('rupee sign', 'VK-DEMOBK-S', '₹75 paid to demo@upi via UPI'),
  // Wallets
  ('wallet payment', 'JM-PAYTMB-S', 'Paid Rs.60 to DEMO JUICE from Paytm Wallet'),
  ('wallet top-up', 'JM-MOBIKW-S', 'Rs 500 added to your MobiKwik wallet'),
  ('wallet cashback', 'JM-PAYTMB-S', 'Cashback of Rs 25 credited to your Paytm Wallet'),
  // FASTag
  (
    'toll',
    'AX-NETCFT-S',
    'Rs 85.00 deducted from FASTag for vehicle MH12AB1234 at DEMO TOLL PLAZA. Bal Rs 415',
  ),
  ('FASTag recharge', 'AX-DEMOBK-S', 'Your FASTag wallet has been recharged with Rs 500'),
];

const otps = <Case>[
  ('login OTP', 'AD-DEMOBK-S', '123456 is your OTP for login. Do not share it with anyone'),
  (
    'payment OTP',
    'AD-HDFCBK-S',
    'OTP is 654321 for txn of Rs 1,200.00 at DEMO STORE on Card XX9876. Valid for 5 min',
  ),
  (
    'OTP that looks like a debit',
    'AD-DEMOBK-S',
    'Use OTP 112233 to pay. Rs 500 will be debited from A/c XX1234',
  ),
  (
    'OTP inside the advice',
    'AD-DEMOBK-S',
    'Do not share OTP 445566 with anyone. Rs 500 debited from A/c XX1234 on approval',
  ),
  (
    'one-time password',
    'AD-DEMOBK-S',
    'Your One Time Password for Rs 500 spent on Card XX9876 is 998877',
  ),
  ('code first', 'AD-DEMOBK-S', '<#> 778899 is your code to authorise Rs 500 paid from A/c XX1234'),
  ('verification code', 'VM-DEMOAP-S', 'Your verification code is 4455'),
];

const others = <Case>[
  // Promos
  (
    'loan advert',
    'AD-DEMOBK-P',
    'Pre-approved personal loan of Rs 5,00,000! Get it credited to your account in minutes. Apply now',
  ),
  (
    'cashback advert',
    'AD-DEMOCD-P',
    'Spend Rs 2000 on Card ending 9876 and get Rs 200 cashback credited. T&C apply',
  ),
  ('discount', 'VM-DEMOSH-P', 'Flat 50% off up to Rs 500 when you pay with UPI. Use code DEMO50'),
  ('offer on a txn', 'AD-DEMOCD-P', 'Get 10% off on your next txn. Txn Rs 500 or more. T&C apply'),
  ('gaming bonus', 'VM-DEMOGM-P', 'Rs 500 bonus added to your wallet. Play now!'),
  (
    'EMI conversion offer',
    'AD-DEMOCD-S',
    'Your transaction of Rs 8000 on Card XX9876 can be converted to EMI at a low rate',
  ),
  // Bill reminders
  (
    'card statement',
    'AD-DEMOCD-S',
    'Card XX9876 statement: Total amount due Rs 12,000, min amount due Rs 600, due date 20-01-26. Ignore if already paid',
  ),
  (
    'electricity bill',
    'VM-DEMOEB-S',
    'Your bill of Rs 1,450 for account 100200300 is due on 15-01-26. Pay now to avoid charges',
  ),
  (
    'reminder with an old payment',
    'VM-DEMOEB-S',
    'Bill of Rs 900 for account 100200300 is due on 15-01-26. Last payment of Rs 850 received',
  ),
  (
    'upcoming auto-debit',
    'AD-DEMOBK-S',
    'Rs 199 will be debited from A/c XX1234 on 10-01-26 for DEMO VIDEO mandate',
  ),
  (
    'collect request',
    'VK-DEMOBK-S',
    'demo@upi has requested Rs 300 on UPI. On approval, Rs 300 will be debited from your A/c XX1234',
  ),
  // Other
  ('balance only', 'AD-DEMOBK-S', 'Available balance in A/c XX1234 is Rs 10,000.00 as on 01-01-26'),
  ('delivery', 'VM-DEMODL-S', 'Your parcel 1234567890 was sent today'),
  ('shop order', 'VM-DEMOSH-S', 'We received your order worth Rs 700. It arrives tomorrow'),
  ('friend with +91', '+919999900000', 'I paid Rs 500 to your account by UPI'),
  ('friend without +91', '9999900000', 'Sent Rs 500 on gpay'),
  ('empty', '', ''),
];

void main() {
  group('isLikelyTransactionSms', () {
    for (final (name, sender, body) in transactions) {
      test('accepts: $name', () => expect(isLikelyTransactionSms(sender, body), isTrue));
    }
    for (final (name, sender, body) in [...otps, ...others]) {
      test('rejects: $name', () => expect(isLikelyTransactionSms(sender, body), isFalse));
    }
  });

  test('says why a message is skipped', () {
    const bank = 'AD-DEMOBK-S';
    for (final (sender, body, reason) in [
      (bank, '123456 is your OTP for Rs 500', SkipReason.otp),
      ('+919999900000', 'I paid Rs 500 by UPI', SkipReason.person),
      (bank, 'Your account was credited', SkipReason.noAmount),
      (bank, 'Rs 500 is waiting in your account', SkipReason.notCompleted),
      (bank, 'Payment of Rs 500 is overdue', SkipReason.reminder),
      (bank, 'Offer: Rs 500 credited to your wallet', SkipReason.advert),
      ('VM-DEMOSH-S', 'We received Rs 700', SkipReason.noAccount),
    ]) {
      expect(whySkipped(sender, body)?.reason, reason, reason: body);
    }
    expect(whySkipped(bank, 'Payment of Rs 500 is overdue')?.word, 'is overdue');
  });

  group('isOtpSms', () {
    for (final (name, _, body) in otps) {
      test('detects: $name', () => expect(isOtpSms(body), isTrue));
    }
    for (final (name, _, body) in transactions) {
      test('does not flag: $name', () => expect(isOtpSms(body), isFalse));
    }
  });
}
