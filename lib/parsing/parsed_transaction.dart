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

/// What one SMS says about a transaction. Details the message doesn't give are null.
class ParsedTransaction {
  const ParsedTransaction({
    required this.amountMinor,
    required this.currency,
    required this.direction,
    required this.kind,
    required this.merchant,
    required this.account,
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

  /// Last digits of the owner's account or card.
  final String? account;
  final String? reference;

  /// Midnight when the message gives an earlier date, because the time isn't known.
  final DateTime occurredAt;

  /// The parser had to guess something.
  final bool needsReview;
}
