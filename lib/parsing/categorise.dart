import 'parsed_transaction.dart';

enum CategoryGroup {
  everyday('Everyday'),
  gettingAround('Getting around'),
  home('Home'),
  life('Life'),
  money('Money'),
  rest('Everything else');

  const CategoryGroup(this.label);

  final String label;
}

/// The names are stored in the database, so never rename or remove one without a migration.
enum Category {
  food('Food and dining', CategoryGroup.everyday),
  groceries('Groceries', CategoryGroup.everyday),
  shopping('Shopping', CategoryGroup.everyday),
  personalCare('Personal care and fitness', CategoryGroup.everyday),
  fuel('Fuel', CategoryGroup.gettingAround),
  transport('Local transport', CategoryGroup.gettingAround),
  travel('Travel', CategoryGroup.gettingAround),
  home('Rent and home', CategoryGroup.home),
  homeServices('Home services', CategoryGroup.home),
  bills('Bills and utilities', CategoryGroup.home),
  mobile('Mobile and internet', CategoryGroup.home),
  health('Health', CategoryGroup.life),
  education('Education', CategoryGroup.life),
  entertainment('Entertainment', CategoryGroup.life),
  subscriptions('Subscriptions', CategoryGroup.life),
  family('Family and friends', CategoryGroup.life),
  gifts('Gifts and donations', CategoryGroup.life),
  insurance('Insurance', CategoryGroup.money),
  loans('Loans and EMIs', CategoryGroup.money),

  /// Still the owner's money, so it isn't counted as spent.
  investments('Investments and savings', CategoryGroup.money),
  taxes('Taxes and government fees', CategoryGroup.money),
  charges('Bank charges', CategoryGroup.money),
  other('Other', CategoryGroup.rest);

  const Category(this.label, this.group);

  final String label;
  final CategoryGroup group;
}

/// The parts of a saved transaction that choosing a category needs.
typedef CategoryInput = ({
  int id,
  Direction direction,
  TransactionKind kind,
  bool isSelfTransfer,
  int? relatedTo,
  String? merchant,

  /// What the owner chose for this transaction only.
  Category? ownCategory,

  /// From [categoryFromWording], saved at import because the message text isn't.
  Category? wordingCategory,
});

/// Identifies a merchant whatever the capitals, spaces and punctuation. Null when there is no name.
String? merchantKey(String? merchant) =>
    merchant == null ? null : _keys.putIfAbsent(merchant, () => _merchantKey(merchant));

// Every payment asks for these again after each change, and there are far fewer merchants.
final _keys = <String, String?>{};
final _ruleCategories = <String, Category?>{};

String? _merchantKey(String merchant) {
  final key = merchant
      .toLowerCase()
      .replaceAll(RegExp(r'\b(pvt|private|ltd|limited)\b\.?'), '')
      .replaceAll(RegExp(r'[^\p{L}\p{N}@]', unicode: true), '');
  return key.isEmpty ? null : key;
}

/// Only money that left for good needs a category.
bool isSpending(Direction direction, TransactionKind kind, {required bool isSelfTransfer}) =>
    direction == Direction.debit && kind == TransactionKind.payment && !isSelfTransfer;

/// The category of each transaction that has one: the owner's choice for it, then their choice for
/// the merchant, then the built-in rules, then [suggestions] from the model. Both maps are by
/// [merchantKey]. A refund takes the category of the original payment.
Map<int, Category> chooseCategories(
  Iterable<CategoryInput> transactions,
  Map<String, Category> merchantChoices, {
  Map<String, Category> suggestions = const {},
}) {
  final categories = <int, Category>{};
  for (final t in transactions) {
    if (!isSpending(t.direction, t.kind, isSelfTransfer: t.isSelfTransfer)) continue;
    final category =
        t.ownCategory ??
        automaticCategory(t.merchant, merchantChoices, wording: t.wordingCategory) ??
        suggestions[merchantKey(t.merchant)];
    if (category != null) categories[t.id] = category;
  }
  for (final t in transactions) {
    final isRefund = t.kind == TransactionKind.refund || t.kind == TransactionKind.reversal;
    final original = isRefund ? categories[t.relatedTo] : null;
    if (original != null) categories[t.id] = original;
  }
  return categories;
}

Category? automaticCategory(
  String? merchant,
  Map<String, Category> merchantChoices, {
  Category? wording,
}) =>
    merchantChoices[merchantKey(merchant)] ??
    (merchant == null
        ? null
        : _ruleCategories.putIfAbsent(merchant, () => _firstMatch(_merchantRules, merchant))) ??
    wording;

/// The category that a message's wording makes clear, whoever the merchant is.
Category? categoryFromWording(String body) => _firstMatch(_wordingRules, body);

Category? _firstMatch(List<(Category, RegExp)> rules, String text) =>
    rules.where((rule) => rule.$2.hasMatch(text)).firstOrNull?.$1;

RegExp _pattern(String source) => RegExp(source, caseSensitive: false);

// The first match wins, so "Swiggy Instamart" is groceries. Names that could mean several things,
// such as a bare "Amazon Pay" or "Reliance", are left for the model or the owner.
final _merchantRules = [
  (
    Category.subscriptions,
    _pattern(
      r'netflix|hotstar|spotify|sony ?liv|\bzee5\b|prime video|amazon prime|youtube|'
      r'\bicloud\b|google one|\bsubscription\b',
    ),
  ),
  (
    Category.insurance,
    _pattern(r'\blic of india\b|policybazaar|\b(insurance|life insurance|insurance premium)\b'),
  ),
  (
    Category.loans,
    _pattern(r'bajaj fin(ance|serv)|muthoot fin|kreditbee|\b(emi|loan|housing finance)\b'),
  ),
  (
    Category.investments,
    _pattern(
      r'zerodha|\bgroww\b|upstox|indmoney|\bkuvera\b|angel one|indian clearing corp|'
      r'\b(mutual funds?|sip|ppf|nps|fixed deposit|recurring deposit)\b',
    ),
  ),
  (
    Category.taxes,
    _pattern(r'\b(income tax|property tax|gst payment|challan|parivahan|passport seva)\b'),
  ),
  (
    Category.groceries,
    _pattern(
      r'instamart|blinkit|grofers|zepto|big ?basket|dmart|d-mart|jio ?mart|dunzo|milk ?basket|'
      r'country delight|licious|\b(grocer(y|ies)|supermarket|kirana|provision stores?|vegetables?|'
      r'fruits?|milk|dairy)\b',
    ),
  ),
  (
    Category.food,
    _pattern(
      r'swiggy|zomato|domino|mcdonald|\bkfc\b|burger king|pizza hut|starbucks|haldiram|barbeque|'
      r'eatsure|faasos|chaayos|\b(restaurant|cafe|café|coffee|tea|chai|bakery|bakers|sweets|dhaba|'
      r'hotel & restaurant|biryani|canteen|juice|lunch|dinner|breakfast|snacks?)\b',
    ),
  ),
  (
    Category.fuel,
    _pattern(
      r'\bhpcl\b|\bbpcl\b|\biocl\b|indian ?oil|bharat petroleum|hindustan petroleum|nayara|'
      r'\b(petrol|petroleum|diesel|fuels?|filling station)\b',
    ),
  ),
  (
    Category.travel,
    _pattern(
      r'irctc|redbus|make ?my ?trip|goibibo|ixigo|cleartrip|yatra|\bindigo\b|air ?india|spicejet|'
      r'akasa|\boyo\b|airbnb|booking\.com|\b(train|railways?|flight|airlines?|resorts?)\b',
    ),
  ),
  (
    Category.transport,
    _pattern(
      r'\buber\b|olacabs|ola cabs|rapido|fastag|namma yatri|'
      r'\b(toll|metro|parking|taxi|auto|cab|bus)\b',
    ),
  ),
  (
    Category.health,
    _pattern(
      r'apollo|pharmeasy|netmeds|\b1 ?mg\b|medplus|practo|\b(pharmacy|pharma|medicals?|medicines?|'
      r'chemists?|hospitals?|clinic|diagnostics?|dental|doctor)\b',
    ),
  ),
  (
    Category.entertainment,
    _pattern(r'book ?my ?show|\bpvr\b|\binox\b|cinepolis|playstation|\b(cinemas?|movies?)\b'),
  ),
  (
    Category.mobile,
    _pattern(
      r'airtel|\bjio\b|vodafone|\bvi\b|bsnl|tata ?play|tata ?sky|dish ?tv|act fibernet|'
      r'\b(broadband|recharge|wifi)\b',
    ),
  ),
  (
    Category.bills,
    _pattern(
      r'bescom|tneb|tangedco|msedcl|mahavitaran|\bbses\b|torrent power|adani electricity|'
      r'tata power|indane|\b(electricity|water bill|gas bill)\b',
    ),
  ),
  (
    Category.shopping,
    _pattern(
      r'amazon(?! ?pay)|flipkart|myntra|ajio|meesho|nykaa|tata ?cliq|snapdeal|croma|'
      r'reliance digital|decathlon|\bikea\b|lifestyle|pantaloons|westside|\bzudio\b|lenskart',
    ),
  ),
  (
    Category.education,
    _pattern(
      r'udemy|coursera|byju|unacademy|\b(school|college|university|tuition|academy|vidyalaya)\b',
    ),
  ),
  (Category.personalCare, _pattern(r'\bcult ?fit\b|\b(gym|salon|haircut|barber)\b')),
  (Category.homeServices, _pattern(r'urban ?company|\b(plumber|electrician|laundry|maid)\b')),
  (Category.home, _pattern(r'nobroker|\b(rent|house ?rent|society maintenance)\b')),
];

final _wordingRules = [
  (Category.loans, _pattern(r'\bloan emi\b|\bemi (?:for|of|towards) (?:\S+ ){0,4}loan\b')),
  (Category.insurance, _pattern(r'\binsurance premium\b')),
  (Category.investments, _pattern(r'\bsip (?:instal|purchase)')),
  (Category.transport, _pattern(r'\b(fastag|toll plaza)\b')),
  // Card messages also mention surcharges on other payments.
  (Category.fuel, _pattern(r'\bpetrol\b|\bfuel\b(?! surcharge)')),
  (
    Category.mobile,
    _pattern(
      r'\b(mobile|prepaid|postpaid|dth) (?:\w+ ){0,2}(recharge|bill)|\brecharge of\b|'
      r'\b(broadband|landline) bill\b',
    ),
  ),
  (Category.bills, _pattern(r'\b(electricity|water|gas) bill\b')),
];
