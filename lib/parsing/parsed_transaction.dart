enum Direction { debit, credit }

enum TransactionKind {
  /// Money paid out, or income when the direction is credit.
  payment,
  refund,

  /// Declined or failed. Never counts as spending.
  failed,
  reversal,

  /// Between the owner's own accounts, including credit card bills and wallet top-ups.
  transfer,
  cashWithdrawal,
}

/// The names are stored in the database, so never rename or remove one without a migration.
enum AccountType {
  /// Includes current accounts, and debit cards, which pay from one.
  savings('Savings account'),
  creditCard('Credit card'),

  /// Prepaid, including FASTag.
  wallet('Wallet');

  const AccountType(this.label);

  final String label;
}

/// What one SMS says about the owner's account.
class AccountDetails {
  const AccountDetails({this.bank, this.number, this.type, this.linkedCard, this.balanceMinor});

  /// The bank or app that holds the account.
  final String? bank;

  /// Last digits of the account, the card or a FASTag's vehicle.
  final String? number;
  final AccountType? type;

  /// Last digits of the debit card that pays from this account, when the message names both.
  final String? linkedCard;

  /// Paise in the account after the message. For a credit card, the available limit.
  final int? balanceMinor;
}

/// What one SMS says about a transaction. Details the message doesn't give are null.
class ParsedTransaction {
  const ParsedTransaction({
    required this.amountMinor,
    required this.currency,
    required this.direction,
    required this.kind,
    required this.merchant,
    required this.accountDetails,
    required this.reference,
    required this.occurredAt,
    required this.needsReview,
  });

  /// Paise for INR, and hundredths of the unit for every other currency.
  final int amountMinor;

  /// ISO code, such as INR.
  final String currency;
  final Direction direction;
  final TransactionKind kind;
  final String? merchant;

  final AccountDetails accountDetails;
  String? get account => accountDetails.number;
  final String? reference;

  /// Midnight when the message gives an earlier date, because the time isn't known.
  final DateTime occurredAt;

  /// The parser had to guess something.
  final bool needsReview;
}
