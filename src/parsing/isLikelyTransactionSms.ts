/**
 * Decides whether an SMS reports a real money movement (or a failed attempt at one).
 *
 * The order matters: OTPs are rejected first, then messages from people. After that a message
 * needs an amount, a completed-transaction word and a sign that a bank, card, wallet, UPI or
 * FASTag is involved. Adverts and bill reminders often mention all three, so messages that look
 * like those need stronger proof.
 */
export function isLikelyTransactionSms(sender: string, body: string): boolean {
  if (isOtpSms(body) || isPersonalSender(sender)) return false;

  const fullText = body.replace(/\s+/g, ' ');
  const text = removeHypotheticals(fullText);
  if (!AMOUNT.test(text)) return false;

  const hasMovement = MOVEMENT.test(text);
  if (!hasMovement && !ATTEMPT.test(text)) return false;

  const hasReference = ACCOUNT_NUMBER.test(text) || VEHICLE.test(text) || PAYMENT_REF.test(text);
  if (REMINDER.test(fullText)) return hasReference && ACCOUNT_MOVEMENT.test(text);
  if (PROMO.test(fullText)) return hasReference && hasMovement;

  return hasReference || FINANCE_WORD.test(text) || FINANCE_SENDER.test(sender);
}

/** True for messages that carry a one-time code. These must never be stored. */
export function isOtpSms(body: string): boolean {
  if (CODE_FIRST.test(body)) return true;
  // Banks add "never share your OTP" to real transaction alerts, so ignore that advice.
  return body
    .split(/[.!?;,\n]+(?:\s|$)|\s-\s/)
    .filter((clause) => !isSafetyAdvice(clause))
    .some((clause) => OTP_WORD.test(clause));
}

function isSafetyAdvice(clause: string): boolean {
  return (
    /\b(never|not|don['’]?t|no ?one|nobody)\b/i.test(clause) &&
    /\b(share|ask|asks|disclose|reveal|tell|forward)\b/i.test(clause) &&
    !/\b\d{4,8}\b/.test(clause)
  );
}

/** Banks use names or short codes. A full phone number means a person. */
function isPersonalSender(sender: string): boolean {
  return !/[a-z]/i.test(sender) && sender.replace(/\D/g, '').length >= 10;
}

/** Drops phrases about money that has not moved, such as "will be debited" or "if already paid". */
function removeHypotheticals(text: string): string {
  return text
    .replace(
      /\b(will|shall|would|can|could|may|might|must|to|not|cannot)\s+(?:\w+\s+)?(?:be|been|get)\s+(?:\w+\s+)?(debited|credited|deducted|charged|paid|refunded|reversed|transferred|added|deposited|received|converted)\b/gi,
      ' ',
    )
    .replace(/\b(if|unless|once|when|in case)\b[^.!?]{0,40}?\b(paid|debited|credited|received|spent)\b/gi, ' ')
    .replace(/\b(get|earn|win|receive)\b[^.!?]{0,60}?\b(credited|refunded|added|deposited)\b/gi, ' ');
}

const OTP_WORD =
  /\b(otp|o\.t\.p|one[\s-]?time[\s-]?(password|passcode|pass code|pin|code)|(verification|security|login|log-in|authentication|authorisation|authorization|access|confirmation|secret)\s+(code|pin)|passcode)\b/i;
const CODE_FIRST = /^\W*\d{4,8}\s+is\s+(your|the)\b/i;

const CURRENCY = '(?:rs|inr|₹|rupees|usd|eur|gbp|aed|sgd|cad|aud|thb|jpy|\\$|€|£)';
const AMOUNT = new RegExp(
  [
    `(?:^|[^a-z])${CURRENCY}\\s*[.:]?\\s*\\d`,
    `\\d\\s*(?:rs|inr|rupees)\\b`,
    // Some UPI alerts have no currency: "A/C X1234 debited by 250.0"
    `\\b(?:debited|credited)\\s+(?:by|with|for)\\s+\\d`,
  ].join('|'),
  'i',
);

const ACCOUNT_MOVEMENT = /\b(debited|credited|deducted|withdrawn|spent)\b/i;
const MOVEMENT =
  /\b(debited|credited|deducted|withdrawn|spent|paid|sent|received|charged|transferred|deposited|refunded|reversed|added|loaded|recharged)\b/i;
/** Weaker wording that also appears in adverts, plus failed attempts. */
const ATTEMPT =
  /\b(txn|transaction|payment|purchase|withdrawal|refund|transfer|debit|credit)\s+(?:\w+\s+)?(of|for|at|alert|successful|failed|declined)\b|\b(declined|failed|unsuccessful|bounced|dishonou?red|returned)\b|\bused\s+(for|at)\b/i;

const ACCOUNT_NUMBER =
  /(?:\ba\/?c|\bacct?|\baccount|\bcard|\bending)\.?\s*(?:no\.?|number)?\s*(?:ending|linked)?\s*(?:with|in)?\s*[:-]?\s*[x*.\s-]*\d{3,}/i;
const VEHICLE = /\b[a-z]{2}[\s-]?\d{1,2}[\s-]?[a-z]{1,3}[\s-]?\d{4}\b/i;
const PAYMENT_REF =
  /\b(ref|refno|reference|utr|rrn|upi|imps|neft|txn|transaction)\b[\s.:/-]*(?:(?:no|id|ref|number)\b[\s.:/-]*)*[a-z]{0,6}\d{6,}/i;

const FINANCE_WORD =
  /\b(a\/c|account|bank|debit card|credit card|upi|vpa|wallet|fastag|netc|neft|imps|rtgs|atm|paytm|phonepe|google pay|gpay|amazon pay|mobikwik|freecharge)\b/i;
const FINANCE_SENDER =
  /(hdfc|icici|sbi|axis|kotak|pnb|bob|canbnk|canara|union|idfc|indus|yesb|fedbnk|federal|rbl|idbi|iob|indbnk|centbk|bnk|bank|card|citi|hsbc|amex|onecrd|slice|paytm|pytm|phonpe|phonepe|gpay|mobikw|freech|amzn?pay|apay|fastag|netc)/i;

const REMINDER =
  /\b(due\s+(date|on|by|in|today|tomorrow)|(is|are|now)\s+(over)?due|overdue|(total|min|minimum)\s+(amt\.?|amount)?\s*(due|payable)|outstanding|(bill|statement|invoice)\s+(is|has been|for|of|dated)|pay\s+(now|by|before)|reminder|requested|requesting)\b/i;
const PROMO =
  /\b(up\s?to|offers?|coupon|promo|voucher|use code|pre-?approved|apply now|(shop|buy|play|order|book|install|download)\s+now|hurry|lucky|win|eligible|t&c|limited (time|period)|(instant|personal|gold|home) loan|congrat\w*|sale|exclusive|avail\s+(now|the|this|your|of|a))\b|\d\s?%\s*(off|cashback|discount)|\bconvert(ed)?\b.*\bemi\b/i;
