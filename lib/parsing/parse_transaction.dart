import 'banks.dart';
import 'parsed_transaction.dart';
import 'transaction_sms.dart';

/// Raise this when parsing or categoryFromWording changes, so messages that were already imported
/// are parsed again.
const parserVersion = 6;

/// Extracts the transaction from an SMS, or returns null when it isn't a transaction message.
ParsedTransaction? parseTransaction({
  required String sender,
  required String body,
  required DateTime receivedAt,
}) {
  if (!isLikelyTransactionSms(sender, body)) return null;
  final text = removeHypotheticals(body.replaceAll(RegExp(r'\s+'), ' ')).trim();

  final amounts = _findAmounts(text);
  if (amounts.isEmpty) return null;
  final amount = amounts.first;

  final kindFromText = _findKind(text);
  final (direction, directionIsClear) = _isShopReceipt(sender, text)
      ? (Direction.debit, true)
      : _findDirection(text, kindFromText);

  final kind = kindFromText ?? _kindFor(direction, text);
  return ParsedTransaction(
    amountMinor: amount.minor,
    currency: amount.currency,
    direction: direction,
    kind: kind,
    merchant: _findMerchant(text, direction),
    accountDetails: _findAccountDetails(sender, text, direction, kind),
    reference: _reference.firstMatch(text)?.group(1)?.toUpperCase(),
    occurredAt: _findDate(text, receivedAt),
    needsReview: !directionIsClear || amounts.any((other) => other != amount),
  );
}

/// Reads a message that only reports a balance. Returns null for transactions and everything else.
AccountDetails? parseBalance({required String sender, required String body}) {
  if (!canReportBalance(sender, body) || isLikelyTransactionSms(sender, body)) return null;
  final text = body.replaceAll(RegExp(r'\s+'), ' ').trim();
  final details = _findAccountDetails(sender, text, Direction.debit, null);
  final isKnown = details.number != null || details.type == AccountType.wallet;
  return isKnown && details.balanceMinor != null ? details : null;
}

RegExp _pattern(String source) => RegExp(source, caseSensitive: false);

// Amount

typedef _Amount = ({int minor, String currency});

const _number = r'(\d[\d,]*(?:\.\d{1,2})?)(?!\d)';
final _currencyFirst = _pattern(
  '(?:^|[^a-z])(rs|inr|₹|rupees|usd|eur|gbp|aed|sgd|cad|aud|thb|jpy|\\\$|€|£)\\s*[.:]?\\s*$_number',
);
final _currencyLast = _pattern('(?:^|[^\\d.,])$_number\\s*(?:rs|inr|rupees)\\b');
final _noCurrency = _pattern('\\b(?:debited|credited)\\s+(?:by|with|for)\\s+$_number');

/// Words just before an amount that isn't the transaction itself.
final _otherAmount = _pattern(
  r'\b(bal|balance|limit|lmt|outstanding|due|fee|fees|charges?|gst|cashback|points|worth)\b'
  r'[^.;]{0,25}$',
);

/// Amounts that could be the transaction, in the order they appear.
List<_Amount> _findAmounts(String text) {
  for (final pattern in [_currencyFirst, _currencyLast, _noCurrency]) {
    final all = <_Amount>[];
    final likely = <_Amount>[];
    for (final match in pattern.allMatches(text)) {
      final hasCurrency = pattern == _currencyFirst;
      final minor = toMinor(match.group(hasCurrency ? 2 : 1)!);
      if (minor == null || minor == 0) continue;
      final amount = (minor: minor, currency: hasCurrency ? _currencyCode(match.group(1)!) : 'INR');
      all.add(amount);
      final before = text.substring(0, match.start + 1);
      if (!_otherAmount.hasMatch(before)) likely.add(amount);
    }
    if (likely.isNotEmpty) return likely;
    if (all.isNotEmpty) return all;
  }
  return const [];
}

/// Reads an amount typed by the owner, or returns null when it isn't a positive amount in rupees.
int? parseTypedAmount(String input) {
  final text = input.replaceAll(RegExp(r'[₹,\s]'), '');
  if (!RegExp(r'^\d{1,9}(\.\d{0,2})?$|^\.\d{1,2}$').hasMatch(text)) return null;
  final minor = toMinor(text.startsWith('.') ? '0$text' : text)!;
  return minor == 0 ? null : minor;
}

/// "1,250.5" becomes 125050. Works on the digits, so no decimal is ever stored as a float.
int? toMinor(String number) {
  final parts = number.replaceAll(',', '').split('.');
  if (parts[0].length > 12) return null;
  final fraction = parts.length > 1 ? parts[1].padRight(2, '0') : '00';
  return int.parse(parts[0]) * 100 + int.parse(fraction);
}

String _currencyCode(String symbol) => switch (symbol.toLowerCase()) {
  'rs' || 'inr' || '₹' || 'rupees' => 'INR',
  r'$' => 'USD',
  '€' => 'EUR',
  '£' => 'GBP',
  final code => code.toUpperCase(),
};

// Kind and direction

final _reversal = _pattern(r'\brevers(ed|al)\b');
final _refund = _pattern(r'\brefund(ed)?\b');
final _failed = _pattern(
  r'\b(declined|failed|unsuccessful|bounced|dishonou?red|returned|'
  r'(not|could not be|cannot be|unable to be) (processed|completed))\b',
);
final _ifFailed = _pattern(r'\b(if|in case|for (any )?failed)\b[^.!?;]*');
final _cardBill = _pattern(
  r'\b(credit card|card|cc) (bill )?(payment|pymt)\b|\bcard bill\b|'
  r'\bpayment\b(?:[^.]|\.\d){0,40}\breceived\b(?:[^.]|\.\d){0,40}\bcredit card\b|'
  r'\breceived\b(?:[^.]|\.\d){0,20}\bpayment\b(?:[^.]|\.\d){0,40}\bcredit card\b',
);
final _topUp = _pattern(
  r'\b(added|loaded|credited|recharged?)\b(?:[^.]|\.\d){0,40}\b(wallet|fastag)\b|'
  r'\b(wallet|fastag)\b(?:[^.]|\.\d){0,40}\b(loaded|credited|recharged?)\b',
);
final _cash = _pattern(r'\b(atm|cash withdrawal|cash wdl)\b');

/// Kinds that the wording settles whatever the direction.
TransactionKind? _findKind(String text) {
  if (_reversal.hasMatch(text)) return TransactionKind.reversal;
  if (_refund.hasMatch(text)) return TransactionKind.refund;
  if (_failed.hasMatch(text.replaceAll(_ifFailed, ' '))) return TransactionKind.failed;
  return null;
}

TransactionKind _kindFor(Direction direction, String text) {
  if (_cardBill.hasMatch(text)) return TransactionKind.transfer;
  if (direction == Direction.credit) {
    return _topUp.hasMatch(text) ? TransactionKind.transfer : TransactionKind.payment;
  }
  return _cash.hasMatch(text) ? TransactionKind.cashWithdrawal : TransactionKind.payment;
}

final _paymentReceived = _pattern(
  r'\breceived (?:your |the |a )?payment\b|\bpayment\b(?:[^.]|\.\d){0,60}\breceived\b(?! from (?!you))',
);

/// "We have received your payment" from a shop or biller: the owner paid.
bool _isShopReceipt(String sender, String text) =>
    bankOfSender(sender) == null &&
    _paymentReceived.hasMatch(text) &&
    !_accountNumber.hasMatch(text) &&
    !_walletWord.hasMatch(text) &&
    _findKind(text) == null;

final _toBeneficiary = _pattern(r'\bcredited to (the |your )?(beneficiary|payee)\b');
final _directionWord = _pattern(
  r'\b(?:(?<credit>transferred\b(?:[^.]|\.\d){0,60}\bcredited to your|sent (?:to )?you|'
  r'(?:paid|transferred) to your|credited|received|deposited|'
  r'added|loaded|credit (?:alert|of)|(?:wallet|fastag)\b(?:[^.]|\.\d){0,30}\brecharged)|'
  r'(?<debit>debited|deducted|withdrawn|withdrawal|spent|paid|sent|charged|transferred|purchase|'
  r'recharged?|used (?:for|at)|debit (?:alert|of)))\b',
);

/// The first movement word describes the owner's side: "A/c debited; DEMO STORE credited".
(Direction, bool isClear) _findDirection(String text, TransactionKind? kind) {
  if (kind == TransactionKind.refund || kind == TransactionKind.reversal) {
    return (Direction.credit, true);
  }
  if (_toBeneficiary.hasMatch(text)) return (Direction.debit, true);
  final match = _directionWord.firstMatch(text);
  if (match == null) {
    return (Direction.debit, kind == TransactionKind.failed || isPlainTxn(text));
  }
  return (match.namedGroup('credit') != null ? Direction.credit : Direction.debit, true);
}

// Merchant

/// Advice at the end of a message, such as "Not you? Call ...".
final _advice = _pattern(
  r'\b(not (you|done|initiated|authori[sz]ed)|if not|if this|call \+?\d|sms block|to (block|report|'
  r'dispute|stop))\b.*$',
);
final _upiId = _pattern(r'\b([\w.-]+@[a-z][a-z0-9]*)\b(?!\.[a-z])');
final _upiPath = _pattern(r'\bupi/(?:p2[am]/)?\d{6,}/([^/]+)');
final _creditedParty = _pattern(r';\s*([^;]{2,50}?)\s+credited\b');
final _paidTo = _pattern(r'\b(?:at|to|towards|for|info:?)\s+(?=(.{2,60}))');
final _receivedFrom = _pattern(r'\b(?:from|by|at)\s+(?=(.{2,60}))');

final _nameEnd = _pattern(
  r'(?:^|\s)(?:on|ref|refno|upi|via|using|from|by|dated|date|avl|avbl|bal|for|at|not|if|is|was|has|'
  r'through|thru|with|in|and|to|towards|txn|rrn|utr|successful|failed|declined|credited|debited|'
  r'due|linked)\b|[.,:](?:\s|$)|[;()|]|\s-\s|\s?(?:rs|inr)\.?\s*\d|₹',
);
final _notAName = _pattern(
  r"^(your|you|the|a|an|any|a/?c|ac|acct?|account|card|credit card|debit card|vpa|upi|wallet|"
  r'fastag|vehicle|beneficiary|bank|us|rs|inr|x+\d*|\*+\d*|mobile|purchase|payment|txn|'
  r'transaction|[\d\W]+)(?=\W|$)',
);
final _ownBank = _pattern(r'\bbank\b.{0,12}\b(a/?c|acct?|account|card)\b|\b(a/?c|acct)\b');

String? _findMerchant(String fullText, Direction direction) {
  final text = fullText.replaceFirst(_advice, '');

  final path = _upiPath.firstMatch(text);
  if (path != null) {
    final name = _cleanName(path.group(1)!);
    if (name != null) return name;
  }
  final upiId = _upiId.firstMatch(text);
  if (upiId != null) {
    final after = text.substring(upiId.end).replaceFirst(RegExp(r'^\s*\('), ' ');
    return _cleanName(after) ?? upiId.group(1);
  }
  if (direction == Direction.debit) {
    final party = _creditedParty.firstMatch(text);
    if (party != null) return _cleanName(party.group(1)!);
  }
  for (final match in (direction == Direction.debit ? _paidTo : _receivedFrom).allMatches(text)) {
    final name = _cleanName(match.group(1)!);
    if (name != null) return name;
  }
  return null;
}

/// Cuts [raw] where the name ends, or returns null when it isn't a name.
String? _cleanName(String raw) {
  final text = raw.trimLeft();
  final end = _nameEnd.firstMatch(text)?.start ?? text.length;
  final name = text.substring(0, end).replaceAll(RegExp(r'^[\W_]+|[\s.,*_-]+$'), '');
  if (name.length < 2 || !_pattern('[a-z]').hasMatch(name)) return null;
  if (_notAName.hasMatch(name) || _ownBank.hasMatch(name)) return null;
  return name;
}

// Account

final _accountNumber = _pattern(
  r'(?:\b(?<account>a/?c|acct?|account)|\b(?<card>card)|\bending)\.?\s*(?:no\.?|number)?\s*'
  r'(?:ending|linked)?\s*(?:with|in)?\s*[:-]?\s*[x*.\s-]*(?<digits>\d{3,})\b',
);
final _intoOwnAccount = _pattern(r'\b(?:to|in|into|your)\s+(?:[\w.]+\s+){0,3}$');

/// The number that follows belongs to the other person: "sent to A/c XX5678".
final _intoOtherAccount = _pattern(
  r'(?<!\b(?:debited|charged|linked) )\b(?:to|beneficiary|payee)\s+'
  r'(?:(?!(?:from|your|via|using|by|with|on|at)\b)[\w.]+\s+){0,3}$',
);
final _fromOtherAccount = _pattern(
  r'\b(?:from|by)\s+(?:(?!(?:to|your|in|into|on)\b)[\w.]+\s+){0,3}$',
);
final _debitCardBefore = _pattern(r'\bdebit\s*$');
final _creditCardBefore = _pattern(r'\bcredit\s*$');
final _walletWord = _pattern(r'\b(wallet|fastag)\b');
final _fastag = _pattern(r'\bfastag\b');
final _vehicle = _pattern(r'\b[a-z]{2}[\s-]?\d{1,2}[\s-]?[a-z]{1,3}[\s-]?(\d{4})\b');

AccountDetails _findAccountDetails(
  String sender,
  String text,
  Direction direction,
  TransactionKind? kind,
) {
  final isUndone = kind == TransactionKind.refund || kind == TransactionKind.reversal;
  final other = direction == Direction.debit ? _intoOtherAccount : _fromOtherAccount;
  final matches = [
    for (final match in _accountNumber.allMatches(text))
      // "Txn from A/c XX1234 reversed" is a credit, but the account is still the owner's.
      if (isUndone || !_follows(other, text, match)) match,
  ];
  final isTopUp =
      direction == Direction.credit && kind == TransactionKind.transfer && _topUp.hasMatch(text);
  if (_walletWord.hasMatch(text) && (matches.isEmpty || isTopUp)) {
    final isFastag = _fastag.hasMatch(text);
    return AccountDetails(
      bank: isFastag ? 'FASTag' : _walletName(sender, text),
      number: isFastag ? _vehicle.firstMatch(text)?.group(1) : null,
      type: AccountType.wallet,
      balanceMinor: _findBalance(text),
    );
  }

  final senderBank = bankOfSender(sender);
  final bank = senderBank == null || isPaymentApp(senderBank)
      ? bankInText(text) ?? senderBank ?? unknownBankName(sender)
      : senderBank;
  if (matches.isEmpty) return AccountDetails(bank: bank);

  // "Transferred from A/c XX1111 to your A/c XX2222": for a credit, the second one is the owner's.
  var match = direction == Direction.debit
      ? matches.first
      : matches.firstWhere(
          (match) => _intoOwnAccount.hasMatch(text.substring(0, match.start)),
          orElse: () => matches.first,
        );
  final debitCard = matches
      .where((match) => _follows(_debitCardBefore, text, match) && match.namedGroup('card') != null)
      .firstOrNull;
  // "Debit Card XX9876 linked to A/c XX1234": the money is in the account.
  if (match == debitCard) {
    match = matches.firstWhere((other) => other.namedGroup('account') != null, orElse: () => match);
  }

  final limit = _findLimit(text);
  final balance = _findBalance(text);
  final type = switch (match) {
    _ when match == debitCard => AccountType.savings,
    _ when match.namedGroup('account') != null => AccountType.savings,
    _ when _follows(_creditCardBefore, text, match) => AccountType.creditCard,
    _ when bank == 'SBI Card' || bank == 'OneCard' => AccountType.creditCard,
    _ when limit != null => AccountType.creditCard,
    // A plain "Card" with a balance pays from an account.
    _ when balance != null => AccountType.savings,
    _ => null,
  };
  return AccountDetails(
    bank: bank,
    number: _lastDigits(match),
    type: type,
    linkedCard: debitCard == null || debitCard == match ? null : _lastDigits(debitCard),
    balanceMinor: type == AccountType.creditCard ? limit ?? balance : balance,
  );
}

bool _follows(RegExp before, String text, RegExpMatch match) =>
    before.hasMatch(text.substring(0, match.start));

String _lastDigits(RegExpMatch match) {
  final digits = match.namedGroup('digits')!;
  return digits.length > 4 ? digits.substring(digits.length - 4) : digits;
}

String _walletName(String sender, String text) {
  final bank = bankInText(text) ?? bankOfSender(sender) ?? unknownBankName(sender);
  return '$bank Wallet';
}

// Balance

const _balanceAmount =
    '(?:(?!\\b(?:debited|credited|paid|spent|sent)\\b)[^;!?]){0,45}?'
    '(?<minus>-\\s*)?(?:(?:rs|inr|₹)\\s*[.:]?|:)\\s*(?<minus2>-\\s*)?(?<number>\\d[\\d,]*(?:\\.\\d{1,2})?)'
    '(?!\\d|[-/]\\d)\\s*(?<owed>dr\\b)?';

/// Balances that aren't what is in the account now.
final _otherBalance = _pattern(
  r'\b(min|minimum|insufficient|low|average|avg|monthly|quarterly|maintain|outstanding|loan|'
  r'reward|points?|opening|previous)\W+(?:\w+\W+)?$',
);
final _availableBalance = _pattern(
  '\\b(?:avl|avbl|avlb|avlbl|available|avail|aval|clear|clr)\\W{0,2}(?:a/?c )?(?:bal|balance|amt)\\b$_balanceAmount',
);
final _anyBalance = _pattern('\\b(?:bal|balance)\\b(?! transfer)$_balanceAmount');
final _availableLimit = _pattern(
  '\\b(?:avl|avbl|avlb|avlbl|available|avail|aval)\\W{0,2}(?:(?:credit|cr|card)\\W+)?(?:limit|lmt|lim)\\b$_balanceAmount',
);

/// Paise in the account, or null when the message doesn't say.
int? _findBalance(String text) {
  for (final pattern in [_availableBalance, _anyBalance]) {
    for (final match in pattern.allMatches(text)) {
      if (!_follows(_otherBalance, text, match)) return _signedMinor(match);
    }
  }
  return null;
}

int? _findLimit(String text) {
  final match = _availableLimit.firstMatch(text);
  return match == null ? null : _signedMinor(match);
}

int? _signedMinor(RegExpMatch match) {
  final minor = toMinor(match.namedGroup('number')!);
  final isNegative = ['minus', 'minus2', 'owed'].any((name) => match.namedGroup(name) != null);
  return minor == null || !isNegative ? minor : -minor;
}

final _reference = _pattern(
  r'\b(?:ref|refno|reference|utr|rrn|upi|imps|neft|rtgs|txn|transaction)\b[\s.:/#-]*'
  r'(?:(?:no|id|ref|number|reference|is|p2[am])\b[\s.:/#-]*)*([a-z]{0,6}\d{6,})\b',
);

// Date

const _months = [
  'jan',
  'feb',
  'mar',
  'apr',
  'may',
  'jun',
  'jul',
  'aug',
  'sep',
  'oct',
  'nov',
  'dec',
];
final _numericDate = RegExp(r'(?<![\d-])(\d{1,2})([-/.])(\d{1,2})\2(\d{4}|\d{2})(?!\d)');
final _isoDate = RegExp(r'(?<!\d)(\d{4})-(\d{2})-(\d{2})(?!\d)');
final _namedDate = _pattern(
  '(?<!\\d)(\\d{1,2})[-/ ]?(${_months.join('|')})[a-z]*[-/ ,]*(\\d{4}|\\d{2})(?!\\d)',
);

/// The date in the message when it is believable, otherwise when the SMS arrived.
DateTime _findDate(String text, DateTime receivedAt) {
  final dates = [
    for (final m in _numericDate.allMatches(text))
      (m.start, _date(m.group(4)!, int.parse(m.group(3)!), m.group(1)!)),
    for (final m in _isoDate.allMatches(text))
      (m.start, _date(m.group(1)!, int.parse(m.group(2)!), m.group(3)!)),
    for (final m in _namedDate.allMatches(text))
      (m.start, _date(m.group(3)!, _months.indexOf(m.group(2)!.toLowerCase()) + 1, m.group(1)!)),
  ]..sort((a, b) => a.$1.compareTo(b.$1));

  final today = DateTime(receivedAt.year, receivedAt.month, receivedAt.day);
  for (final (_, date) in dates) {
    if (date == null) continue;
    if (date == today) return receivedAt;
    final isRecent = date.isAfter(today.subtract(const Duration(days: 45)));
    if (date.isBefore(today) && isRecent) return date;
  }
  return receivedAt;
}

DateTime? _date(String year, int month, String day) {
  final fullYear = year.length == 2 ? 2000 + int.parse(year) : int.parse(year);
  final date = DateTime(fullYear, month, int.parse(day));
  // DateTime turns 31 February into March, so check that nothing moved.
  return date.month == month && date.day == int.parse(day) ? date : null;
}
