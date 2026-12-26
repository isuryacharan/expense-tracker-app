/// Why a message isn't a transaction.
enum SkipReason { otp, person, noAmount, notCompleted, reminder, advert, noAccount }

/// Whether an SMS reports a real money movement (or a failed attempt at one).
bool isLikelyTransactionSms(String sender, String body) => whySkipped(sender, body) == null;

/// Returns null for a transaction. The word is what made it look like a reminder or an advert.
///
/// The order matters: OTPs are rejected first, then messages from people. After that a message
/// needs an amount, a completed-transaction word and a sign that a bank, card, wallet, UPI or
/// FASTag is involved. Adverts and bill reminders often mention all three, so messages that look
/// like those need stronger proof.
({SkipReason reason, String? word})? whySkipped(String sender, String body) {
  if (isOtpSms(body)) return (reason: SkipReason.otp, word: null);
  if (_isPersonalSender(sender)) return (reason: SkipReason.person, word: null);

  final fullText = body.replaceAll(RegExp(r'\s+'), ' ');
  final text = removeHypotheticals(fullText);
  if (!_amount.hasMatch(text)) return (reason: SkipReason.noAmount, word: null);

  final hasMovement = _movement.hasMatch(text) || isPlainTxn(text);
  if (!hasMovement && !_attempt.hasMatch(text)) {
    return (reason: SkipReason.notCompleted, word: null);
  }

  final hasReference =
      _accountNumber.hasMatch(text) || _vehicle.hasMatch(text) || _paymentRef.hasMatch(text);
  if (_reminder.firstMatch(fullText) case final match?) {
    return hasReference && _accountMovement.hasMatch(text)
        ? null
        : (reason: SkipReason.reminder, word: match[0]);
  }
  if (_promo.firstMatch(fullText) case final match?) {
    return hasReference && hasMovement ? null : (reason: SkipReason.advert, word: match[0]);
  }

  return hasReference || _financeWord.hasMatch(text) || _financeSender.hasMatch(sender)
      ? null
      : (reason: SkipReason.noAccount, word: null);
}

/// Some card alerts have no verb: "Txn Rs.349 On HDFC Bank Card 1234 At DEMO SHOP".
bool isPlainTxn(String text) => _plainTxn.hasMatch(text);

/// Whether a message could tell the balance of the owner's account.
bool canReportBalance(String sender, String body) =>
    !isOtpSms(body) && !_isPersonalSender(sender) && !_promo.hasMatch(body);

/// True for messages that carry a one-time code. These must never be stored.
bool isOtpSms(String body) {
  if (_codeFirst.hasMatch(body)) return true;
  // Banks add "never share your OTP" to real transaction alerts, so ignore that advice.
  return body
      .split(RegExp(r'[.!?;,\n]+(?:\s|$)|\s-\s'))
      .where((clause) => !_isSafetyAdvice(clause))
      .any(_otpWord.hasMatch);
}

bool _isSafetyAdvice(String clause) =>
    _pattern(r"\b(never|not|don['’]?t|no ?one|nobody)\b").hasMatch(clause) &&
    _pattern(r'\b(share|ask|asks|disclose|reveal|tell|forward)\b').hasMatch(clause) &&
    !_pattern(r'\b\d{4,8}\b').hasMatch(clause);

/// Banks use names or short codes. A full phone number means a person.
bool _isPersonalSender(String sender) =>
    !_pattern('[a-z]').hasMatch(sender) && sender.replaceAll(RegExp(r'\D'), '').length >= 10;

/// Drops phrases about money that has not moved, such as "will be debited" or "if already paid".
String removeHypotheticals(String text) =>
    _hypotheticals.fold(text, (result, phrase) => result.replaceAll(phrase, ' '));

RegExp _pattern(String source) => RegExp(source, caseSensitive: false);

final _hypotheticals = [
  _pattern(
    r'\b(will|shall|would|can|could|may|might|must|to|not|cannot)\s+(?:\w+\s+)?(?:be|been|get)\s+'
    r'(?:\w+\s+)?(debited|credited|deducted|charged|paid|refunded|reversed|transferred|added|'
    r'deposited|received|converted)\b',
  ),
  _pattern(
    r'\b(if|unless|once|when|in case)\b[^.!?]{0,40}?\b(paid|debited|credited|received|spent)\b',
  ),
  _pattern(r'\b(get|earn|win|receive)\b[^.!?]{0,60}?\b(credited|refunded|added|deposited)\b'),
];

final _otpWord = _pattern(
  r'\b(otp|o\.t\.p|one[\s-]?time[\s-]?(password|passcode|pass code|pin|code)|'
  r'(verification|security|login|log-in|authentication|authorisation|authorization|access|'
  r'confirmation|secret)\s+(code|pin)|passcode)\b',
);
final _codeFirst = _pattern(r'^\W*\d{4,8}\s+is\s+(your|the)\b');

final _amount = _pattern(
  r'(?:^|[^a-z])(?:rs|inr|₹|rupees|usd|eur|gbp|aed|sgd|cad|aud|thb|jpy|\$|€|£)\s*[.:]?\s*\d|'
  r'\d\s*(?:rs|inr|rupees)\b|'
  // Some UPI alerts have no currency: "A/C X1234 debited by 250.0"
  r'\b(?:debited|credited)\s+(?:by|with|for)\s+\d',
);

final _accountMovement = _pattern(r'\b(debited|credited|deducted|withdrawn|spent)\b');
final _movement = _pattern(
  r'\b(debited|credited|deducted|withdrawn|spent|paid|sent|received|charged|transferred|'
  r'deposited|refunded|reversed|added|loaded|recharged)\b',
);

final _plainTxn = _pattern(r'\b(txn|transaction)\s*:?\s*(rs|inr|₹)\s*[.:]?\s*\d');

/// Weaker wording that also appears in adverts, plus failed attempts.
final _attempt = _pattern(
  r'\b(txn|transaction|payment|purchase|withdrawal|refund|transfer|debit|credit)\s+(?:\w+\s+)?'
  r'(of|for|at|alert|successful|failed|declined)\b|'
  r'\b(declined|failed|unsuccessful|bounced|dishonou?red|returned)\b|\bused\s+(for|at)\b',
);

final _accountNumber = _pattern(
  r'(?:\ba\/?c|\bacct?|\baccount|\bcard|\bending)\.?\s*(?:no\.?|number)?\s*(?:ending|linked)?\s*'
  r'(?:with|in)?\s*[:-]?\s*[x*.\s-]*\d{3,}',
);
final _vehicle = _pattern(r'\b[a-z]{2}[\s-]?\d{1,2}[\s-]?[a-z]{1,3}[\s-]?\d{4}\b');
final _paymentRef = _pattern(
  r'\b(ref|refno|reference|utr|rrn|upi|imps|neft|txn|transaction)\b[\s.:/-]*'
  r'(?:(?:no|id|ref|number)\b[\s.:/-]*)*[a-z]{0,6}\d{6,}',
);

final _financeWord = _pattern(
  r'\b(a\/c|account|bank|debit card|credit card|upi|vpa|wallet|fastag|netc|neft|imps|rtgs|atm|'
  r'paytm|phonepe|google pay|gpay|amazon pay|mobikwik|freecharge)\b',
);
final _financeSender = _pattern(
  'hdfc|icici|sbi|axis|kotak|pnb|bob|canbnk|canara|union|idfc|indus|yesb|fedbnk|federal|rbl|idbi|'
  'iob|indbnk|centbk|bnk|bank|card|citi|hsbc|amex|onecrd|slice|paytm|pytm|phonpe|phonepe|gpay|'
  'mobikw|freech|amzn?pay|apay|fastag|netc',
);

final _reminder = _pattern(
  r'\b(due\s+(date|on|by|in|today|tomorrow)|(is|are|now)\s+(over)?due|overdue|'
  r'(total|min|minimum)\s+(amt\.?|amount)?\s*(due|payable)|outstanding|'
  r'(bill|statement|invoice)\s+(is|has been|for|of|dated)|pay\s+(now|by|before)|reminder|'
  r'requested|requesting)\b',
);
final _promo = _pattern(
  r'\b(up\s?to|offers?|coupon|promo|voucher|use code|pre-?approved|apply now|'
  r'(shop|buy|play|order|book|install|download)\s+now|hurry|lucky|win|eligible|t&c|'
  r'limited (time|period)|(instant|personal|gold|home) loan|congrat\w*|sale|exclusive|'
  r'avail\s+(now|the|this|your|of|a))\b|\d\s?%\s*(off|cashback|discount)|'
  r'\bconvert(ed)?\b.*\bemi\b',
);
