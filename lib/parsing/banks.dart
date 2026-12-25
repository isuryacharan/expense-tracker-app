/// The bank or app behind an SMS sender such as "VM-HDFCBK-S", or null when it isn't a known one.
String? bankOfSender(String sender) {
  final code = _senderCode(sender);
  for (final (name, codes, _) in _banks) {
    if (codes.hasMatch(code)) return name;
  }
  return null;
}

/// The first bank that [text] names. UPI ids don't count, because "@okhdfcbank" says nothing about
/// the owner's account.
String? bankInText(String text) {
  final withoutUpiIds = text.replaceAll(RegExp(r'\S+@\S+'), ' ');
  (int, String)? first;
  for (final (name, _, words) in _banks) {
    final at = words.firstMatch(withoutUpiIds)?.start;
    if (at != null && (first == null || at < first.$1)) first = (at, name);
  }
  return first?.$2;
}

/// Payment apps also report payments from bank accounts.
bool isPaymentApp(String bank) => _apps.contains(bank);

/// What to call a bank that isn't in the list: "AD-DEMOBK-S" becomes "DEMOBK".
String unknownBankName(String sender) => _senderCode(sender);

/// Without the operator in front and the message type at the end.
String _senderCode(String sender) => sender
    .toUpperCase()
    .replaceFirst(RegExp(r'^[A-Z0-9]{2}-'), '')
    .replaceFirst(RegExp(r'-[A-Z]$'), '');

const _apps = {'Paytm', 'PhonePe', 'Google Pay', 'Amazon Pay', 'MobiKwik', 'Freecharge', 'CRED'};

RegExp _pattern(String source) => RegExp(source, caseSensitive: false);

/// Name, sender codes and words in the message. The first match wins, so SBI Card is before SBI.
final _banks = [
  ('SBI Card', _pattern('SBICRD|SBICARD'), _pattern(r'\bsbi (credit )?card\b')),
  ('HDFC Bank', _pattern('HDFC'), _pattern(r'\bhdfc\b')),
  ('ICICI Bank', _pattern('ICICI'), _pattern(r'\bicici\b')),
  ('IDFC FIRST Bank', _pattern('IDFC'), _pattern(r'\bidfc\b')),
  ('IDBI Bank', _pattern('IDBI'), _pattern(r'\bidbi\b')),
  ('Axis Bank', _pattern('AXIS'), _pattern(r'\baxis\b')),
  ('Kotak Bank', _pattern('KOTAK'), _pattern(r'\bkotak\b')),
  ('Paytm', _pattern('PAYTM|PYTM'), _pattern(r'\bpaytm\b')),
  ('PhonePe', _pattern('PHONPE|PHONEPE'), _pattern(r'\bphonepe\b')),
  ('Google Pay', _pattern('GPAY|GOOGLE'), _pattern(r'\b(google pay|gpay)\b')),
  ('Amazon Pay', _pattern('AMZN|AMAZON|APAY'), _pattern(r'\bamazon pay\b')),
  ('MobiKwik', _pattern('MOBIKW|MBKWIK'), _pattern(r'\bmobikwik\b')),
  ('Freecharge', _pattern('FREECH|FRCHRG'), _pattern(r'\bfreecharge\b')),
  ('CRED', _pattern(r'^CRED(IN)?$|CREDCL'), _pattern(r'\bCRED app\b')),
  ('OneCard', _pattern('ONECRD|ONECARD'), _pattern(r'\bonecard\b')),
  ('Punjab National Bank', _pattern('PNB'), _pattern(r'\b(pnb|punjab national bank)\b')),
  (
    'Bank of Baroda',
    _pattern('BOBTXN|BOBSMS|BOBCRD|BOBONE|BARODA|^BOB'),
    _pattern(r'\b(bob|bank of baroda)\b'),
  ),
  ('Canara Bank', _pattern('CANBNK|CANARA'), _pattern(r'\bcanara\b')),
  ('Union Bank', _pattern('UNIONB|UBOI'), _pattern(r'\bunion bank\b')),
  ('IndusInd Bank', _pattern('INDUS'), _pattern(r'\bindusind\b')),
  ('Yes Bank', _pattern('YESB'), _pattern(r'\byes bank\b')),
  ('Federal Bank', _pattern('FEDBNK|FEDERAL|FEDFIB|FEDSCP'), _pattern(r'\bfederal bank\b')),
  ('RBL Bank', _pattern('RBL'), _pattern(r'\brbl\b')),
  ('Indian Overseas Bank', _pattern('IOB'), _pattern(r'\b(iob|indian overseas bank)\b')),
  ('Indian Bank', _pattern('INDBNK|INDBMK'), _pattern(r'\bindian bank\b')),
  ('Central Bank', _pattern('CENTBK|CBOI'), _pattern(r'\bcentral bank of india\b')),
  ('Bank of India', _pattern('BOIIND|^BOI'), _pattern(r'\bbank of india\b')),
  ('Bank of Maharashtra', _pattern('MAHABK|MAHBNK'), _pattern(r'\bbank of maharashtra\b')),
  ('UCO Bank', _pattern('UCOBNK|UCOBK'), _pattern(r'\buco bank\b')),
  ('AU Bank', _pattern('AUBANK|AUBSMS|AUSFB'), _pattern(r'\bau (small finance )?bank\b')),
  ('Bandhan Bank', _pattern('BANDHN|BDNSMS'), _pattern(r'\bbandhan\b')),
  ('Karnataka Bank', _pattern('KBLBNK|KTKBNK'), _pattern(r'\bkarnataka bank\b')),
  ('Karur Vysya Bank', _pattern('KVBANK|KVBL'), _pattern(r'\b(kvb|karur vysya)\b')),
  ('South Indian Bank', _pattern('SIBSMS|SIBLTD'), _pattern(r'\bsouth indian bank\b')),
  ('City Union Bank', _pattern('CUBANK|CUBLTD'), _pattern(r'\bcity union bank\b')),
  ('Citibank', _pattern('CITI'), _pattern(r'\bciti ?bank\b')),
  ('HSBC', _pattern('HSBC'), _pattern(r'\bhsbc\b')),
  ('Standard Chartered', _pattern('SCBANK|STANCH|SCBNK'), _pattern(r'\bstandard chartered\b')),
  ('American Express', _pattern('AMEX|MYAMEX'), _pattern(r'\b(amex|american express)\b')),
  ('Jupiter', _pattern('JUPITR|JTEDGE'), _pattern(r'\bjupiter\b')),
  ('Slice', _pattern('SLICE|SLCEIT'), _pattern(r'\bslice\b')),
  ('SBI', _pattern('SBI'), _pattern(r'\b(sbi|state bank( of india)?)\b')),
];
