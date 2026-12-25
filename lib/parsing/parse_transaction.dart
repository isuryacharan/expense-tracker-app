import 'parsed_transaction.dart';
import 'transaction_sms.dart';

/// Raise this when parsing or categoryFromWording changes, so messages that were already imported are parsed again.
const parserVersion = 3;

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
  final (direction, directionIsClear) = _findDirection(text, kindFromText);

  return ParsedTransaction(
    amountMinor: amount.minor,
    currency: amount.currency,
    direction: direction,
    kind: kindFromText ?? _kindFor(direction, text),
    merchant: _findMerchant(text, direction),
    account: _findAccount(text, direction),
    reference: _reference.firstMatch(text)?.group(1)?.toUpperCase(),
    occurredAt: _findDate(text, receivedAt),
    needsReview: !directionIsClear || amounts.any((other) => other != amount),
  );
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
  if (match == null) return (Direction.debit, kind == TransactionKind.failed);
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

// Account and reference

final _accountNumber = _pattern(
  r'(?:\ba/?c|\bacct?|\baccount|\bcard|\bending)\.?\s*(?:no\.?|number)?\s*(?:ending|linked)?\s*'
  r'(?:with|in)?\s*[:-]?\s*[x*.\s-]*(\d{3,})\b',
);
final _intoOwnAccount = _pattern(r'\b(?:to|in|into|your)\s+(?:[\w.]+\s+){0,3}$');

String? _findAccount(String text, Direction direction) {
  final matches = _accountNumber.allMatches(text).toList();
  if (matches.isEmpty) return null;
  // "Transferred from A/c XX1111 to your A/c XX2222": for a credit, the second one is the owner's.
  final match = direction == Direction.debit
      ? matches.first
      : matches.firstWhere(
          (match) => _intoOwnAccount.hasMatch(text.substring(0, match.start)),
          orElse: () => matches.first,
        );
  final digits = match.group(1)!;
  return digits.length > 4 ? digits.substring(digits.length - 4) : digits;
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
