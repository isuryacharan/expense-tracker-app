import 'package:expense_tracker/parsing/categorise.dart';
import 'package:expense_tracker/parsing/parsed_transaction.dart';
import 'package:flutter_test/flutter_test.dart';

CategoryInput _tx(
  int id, {
  String? merchant,
  Direction direction = Direction.debit,
  TransactionKind kind = TransactionKind.payment,
  bool isSelfTransfer = false,
  int? relatedTo,
  Category? own,
  Category? wording,
}) => (
  id: id,
  direction: direction,
  kind: kind,
  isSelfTransfer: isSelfTransfer,
  relatedTo: relatedTo,
  merchant: merchant,
  ownCategory: own,
  wordingCategory: wording,
);

void main() {
  test('own choice, then merchant choice, then rules', () {
    const merchant = 'Netflix';
    const choices = {'netflix': Category.family};
    Category? choose(CategoryInput t, [Map<String, Category> choices = const {}]) =>
        chooseCategories([t], choices)[t.id];

    expect(choose(_tx(1, merchant: merchant, own: Category.other), choices), Category.other);
    expect(choose(_tx(1, merchant: merchant), choices), Category.family);
    expect(choose(_tx(1, merchant: merchant)), Category.subscriptions);
    expect(choose(_tx(1, merchant: 'DEMO PLACE', wording: Category.travel)), Category.travel);
    expect(choose(_tx(1, merchant: 'DEMO PERSON')), isNull);
    expect(choose(_tx(1)), isNull);
  });

  test('a suggestion only fills a gap', () {
    const suggestions = {'netflix': Category.gifts, 'demoperson': Category.gifts};
    expect(
      chooseCategories(
        [_tx(1, merchant: 'Netflix'), _tx(2, merchant: 'DEMO PERSON'), _tx(3)],
        {},
        suggestions: suggestions,
      ),
      {1: Category.subscriptions, 2: Category.gifts},
    );
  });

  test('categories stored by older versions still exist', () {
    const stored = [
      'food', 'groceries', 'travel', 'shopping', 'bills', 'home', //
      'health', 'entertainment', 'education', 'family', 'other',
    ];
    expect(Category.values.map((category) => category.name), containsAll(stored));
  });

  test('only spending gets a category', () {
    const own = Category.food;
    final none = [
      _tx(1, direction: Direction.credit, own: own),
      _tx(2, kind: TransactionKind.failed, own: own),
      _tx(3, kind: TransactionKind.transfer, own: own),
      _tx(4, kind: TransactionKind.cashWithdrawal, own: own),
      _tx(5, isSelfTransfer: true, own: own),
      _tx(6, direction: Direction.credit, kind: TransactionKind.refund),
    ];
    expect(chooseCategories(none, {}), isEmpty);
  });

  test('a refund follows its payment, in any order', () {
    final refund = _tx(
      1,
      direction: Direction.credit,
      kind: TransactionKind.refund,
      relatedTo: 2,
      merchant: 'Netflix',
    );
    final payment = _tx(2, own: Category.shopping);
    const expected = {1: Category.shopping, 2: Category.shopping};
    expect(chooseCategories([refund, payment], {}), expected);
    expect(chooseCategories([payment, refund], {}), expected);
  });

  test('merchantKey ignores spelling differences only', () {
    for (final name in ['DEMO STORE', 'Demo  Store', 'demo-store.', 'Demo Store Pvt Ltd']) {
      expect(merchantKey(name), 'demostore', reason: name);
    }
    expect(merchantKey('demo.store@okbank'), 'demostore@okbank');
    expect(merchantKey('डेमो'), isNotNull);
    expect(merchantKey('DEMO STORE 2'), isNot('demostore'));
    expect([merchantKey(null), merchantKey(' - ')], [null, null]);
  });

  test('merchant rules', () {
    const expected = {
      'Swiggy': Category.food,
      'SWIGGY INSTAMART': Category.groceries,
      'swiggy.rzp@demobank': Category.food,
      'Vegetables': Category.groceries,
      'Tea': Category.food,
      'IRCTC': Category.travel,
      'UBER INDIA': Category.transport,
      'Apollo Pharmacy': Category.health,
      'BOOKMYSHOW': Category.entertainment,
      'Airtel Prepaid': Category.mobile,
      'AMAZON': Category.shopping,
      'DEMO PUBLIC SCHOOL': Category.education,
      'House rent': Category.home,
      'INDIAN OIL': Category.fuel,
      'TATA POWER': Category.bills,
      'Gym': Category.personalCare,
      'Zerodha Broking': Category.investments,
      'LIC of India': Category.insurance,
      'Personal loan EMI': Category.loans,
      'Income Tax': Category.taxes,
    };
    expected.forEach((name, category) {
      expect(automaticCategory(name, {}), category, reason: name);
    });
    for (final name in ['Amazon Pay', 'DEMO PERSON', 'STEAM TEAM', 'Vijay', 'Autar', 'Parent']) {
      expect(automaticCategory(name, {}), isNull, reason: name);
    }
  });

  test('wording rules', () {
    expect(categoryFromWording('Rs 85 deducted from FASTag for vehicle X'), Category.transport);
    expect(categoryFromWording('Rs 299 paid for mobile recharge'), Category.mobile);
    expect(categoryFromWording('Rs 900 paid towards electricity bill'), Category.bills);
    expect(categoryFromWording('Rs 900 debited towards EMI for your home loan'), Category.loans);
    expect(categoryFromWording('Rs 900 spent. Fuel surcharge waived'), isNull);
    expect(categoryFromWording('Rs 900 debited from A/c XX1234 to DEMO'), isNull);
  });
}
