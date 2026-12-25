import 'parsed_transaction.dart';

/// The names are stored in the database, so never rename or remove one without a migration.
enum Category {
  food('Food and dining'),
  groceries('Groceries'),
  travel('Travel and fuel'),
  shopping('Shopping'),
  bills('Bills and recharges'),
  home('Rent and home'),
  health('Health'),
  entertainment('Entertainment'),
  education('Education'),
  family('Family and friends'),
  other('Other');

  const Category(this.label);

  final String label;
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
String? merchantKey(String? merchant) {
  final key = merchant
      ?.toLowerCase()
      .replaceAll(RegExp(r'\b(pvt|private|ltd|limited)\b\.?'), '')
      .replaceAll(RegExp(r'[^\p{L}\p{N}@]', unicode: true), '');
  return key == null || key.isEmpty ? null : key;
}

/// Only money that left for good needs a category.
bool isSpending(Direction direction, TransactionKind kind, {required bool isSelfTransfer}) =>
    direction == Direction.debit && kind == TransactionKind.payment && !isSelfTransfer;

/// The category of each transaction that has one: the owner's choice for it, then their choice for
/// the merchant, then the built-in rules. A refund takes the category of the original payment.
Map<int, Category> chooseCategories(
  Iterable<CategoryInput> transactions,
  Map<String, Category> merchantChoices,
) {
  final categories = <int, Category>{};
  for (final t in transactions) {
    if (!isSpending(t.direction, t.kind, isSelfTransfer: t.isSelfTransfer)) continue;
    final category =
        t.ownCategory ?? automaticCategory(t.merchant, merchantChoices, wording: t.wordingCategory);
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
    (merchant == null ? null : _firstMatch(_merchantRules, merchant)) ??
    wording;

/// The category that a message's wording makes clear, whoever the merchant is.
Category? categoryFromWording(String body) => _firstMatch(_wordingRules, body);

Category? _firstMatch(List<(Category, RegExp)> rules, String text) =>
    rules.where((rule) => rule.$2.hasMatch(text)).firstOrNull?.$1;

RegExp _pattern(String source) => RegExp(source, caseSensitive: false);

// The first match wins, so "Swiggy Instamart" is groceries. Names that could mean several things,
// such as a bare "Amazon Pay" or "Reliance", are left for the owner.
final _merchantRules = [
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
    Category.travel,
    _pattern(
      r'\buber\b|olacabs|ola cabs|rapido|irctc|redbus|make ?my ?trip|goibibo|ixigo|cleartrip|'
      r'yatra|indigo|air ?india|spicejet|akasa|\bhpcl\b|\bbpcl\b|\biocl\b|indian ?oil|'
      r'bharat petroleum|hindustan petroleum|\b(petrol|diesel|fuels?|filling station|toll|metro|'
      r'parking|taxi|auto|cab|bus|train|railways?)\b',
    ),
  ),
  (
    Category.health,
    _pattern(
      r'apollo|pharmeasy|netmeds|\b1 ?mg\b|medplus|practo|\b(pharmacy|pharma|medicals?|medicines?|'
      r'chemists?|hospital|clinic|diagnostics?|dental|doctor)\b',
    ),
  ),
  (
    Category.entertainment,
    _pattern(
      r'netflix|hotstar|spotify|book ?my ?show|sony ?liv|\bzee5\b|prime video|youtube|pvr|inox|'
      r'cinepolis|playstation|\b(cinemas?|movies?)\b',
    ),
  ),
  (
    Category.bills,
    _pattern(
      r'airtel|\bjio\b|vodafone|\bvi\b|bsnl|tata ?play|tata ?sky|dish ?tv|act fibernet|bescom|'
      r'tneb|tangedco|msedcl|mahavitaran|\bbses\b|torrent power|adani electricity|tata power|'
      r'indane|\b(electricity|broadband|recharge|water bill|gas bill)\b',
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
  (Category.home, _pattern(r'nobroker|urban ?company|\b(rent|house ?rent|society maintenance)\b')),
];

final _wordingRules = [
  (Category.travel, _pattern(r'\b(fastag|toll plaza|petrol|fuel)\b')),
  (
    Category.bills,
    _pattern(
      r'\b(mobile|prepaid|postpaid|dth) (?:\w+ ){0,2}(recharge|bill)|\brecharge of\b|'
      r'\b(electricity|broadband|water|gas|landline) bill\b',
    ),
  ),
];
