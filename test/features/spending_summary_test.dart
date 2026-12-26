import 'package:expense_tracker/data/app_database.dart';
import 'package:expense_tracker/features/notifications/spending_text.dart';
import 'package:expense_tracker/features/overview/spending_summary.dart';
import 'package:expense_tracker/parsing/categorise.dart';
import 'package:expense_tracker/parsing/parsed_transaction.dart';
import 'package:flutter_test/flutter_test.dart';

SavedTransaction _tx(
  int id,
  int amountMinor, {
  DateTime? on,
  Direction direction = Direction.debit,
  TransactionKind kind = TransactionKind.payment,
  String currency = 'INR',
  String? merchant,
  Category? category,
  int? relatedTo,
  bool isSelfTransfer = false,
  bool needsReview = false,
}) => SavedTransaction(
  id: id,
  amountMinor: amountMinor,
  currency: currency,
  direction: direction,
  kind: kind,
  merchant: merchant,
  occurredAt: on ?? DateTime(2026, 1, 5),
  needsReview: needsReview,
  source: TransactionSource.sms,
  receivedAt: on ?? DateTime(2026, 1, 5),
  ownCategory: category,
  relatedTo: relatedTo,
  isSelfTransfer: isSelfTransfer,
);

SavedTransaction _refund(int id, int amountMinor, {int? of, DateTime? on, Category? category}) =>
    _tx(
      id,
      amountMinor,
      on: on,
      direction: Direction.credit,
      kind: TransactionKind.refund,
      relatedTo: of,
      category: category,
    );

Map<DateTime, SpendingSummary> _summarise(List<SavedTransaction> transactions) =>
    summariseMonths(transactions, (t) => t.ownCategory);

void main() {
  final january = DateTime(2026);
  final february = DateTime(2026, 2);

  test('adds spending by month and category', () {
    final months = _summarise([
      _tx(1, 10050, category: Category.food),
      _tx(2, 5000, category: Category.food, on: DateTime(2026, 1, 31, 23, 59)),
      _tx(3, 700, needsReview: true),
      _tx(4, 900, on: february, category: Category.health),
    ]);
    expect(months.keys, unorderedEquals([january, february]));
    expect(months[january]!.spent, 15750);
    expect(months[january]!.byCategory, {Category.food: 15050, null: 700});
    expect(months[january]!.transactions[Category.food]!.map((t) => t.id), [1, 2]);
    expect(months[january]!.needsReview, 1);
    expect(months[february]!.spent, 900);
  });

  test('keeps income, withdrawals and foreign money out of the total', () {
    final month = _summarise([
      _tx(1, 500000, direction: Direction.credit),
      _tx(2, 200000, kind: TransactionKind.cashWithdrawal),
      _tx(3, 1299, currency: 'USD'),
      _tx(4, 100),
    ])[january]!;
    expect((month.spent, month.received, month.withdrawn), (100, 500000, 200000));
    expect(month.foreign, {'USD': 1299});
  });

  test('investments are not spending', () {
    final transactions = [
      _tx(1, 5000, category: Category.investments, merchant: 'FUND'),
      _refund(2, 1000, of: 1, category: Category.investments),
      _tx(3, 100, category: Category.food),
    ];
    final month = _summarise(transactions)[january]!;
    expect((month.spent, month.invested), (100, 4000));
    expect(month.byCategory, {Category.food: 100});
    expect(month.transactions[Category.investments], hasLength(2));
    expect(month.topMerchants(5), isEmpty);
    expect(spentUntil(transactions, (t) => t.ownCategory, january, 31), 100);
  });

  test('ignores transfers, card bills and failed payments', () {
    expect(
      _summarise([
        _tx(1, 100, isSelfTransfer: true),
        _tx(2, 100, isSelfTransfer: true, direction: Direction.credit),
        _tx(3, 100, kind: TransactionKind.transfer),
        _tx(4, 100, kind: TransactionKind.failed),
      ]),
      isEmpty,
    );
  });

  group('refunds', () {
    test('count in the month they arrive', () {
      final months = _summarise([
        _refund(2, 1000, of: 1, on: february, category: Category.shopping),
        _tx(1, 1000, category: Category.shopping),
      ]);
      expect(months[january]!.spent, 1000);
      expect(months[february]!.spent, -1000);
      expect(months[february]!.byCategory, {Category.shopping: -1000});
    });
    test('undo what the original did', () {
      final month = _summarise([
        _tx(1, 100, kind: TransactionKind.failed),
        _refund(2, 100, of: 1),
        _tx(3, 5000, kind: TransactionKind.cashWithdrawal),
        _refund(4, 5000, of: 3),
      ])[january]!;
      expect((month.spent, month.withdrawn, month.received), (0, 0, 0));
    });
    test('without an original are still subtracted', () {
      expect(_summarise([_tx(1, 900), _refund(2, 300)])[january]!.spent, 600);
    });
  });

  test('top merchants combine spellings and subtract refunds', () {
    final month = _summarise([
      _tx(1, 500, merchant: 'DEMO STORE'),
      _tx(2, 700, merchant: 'Demo Store'),
      _tx(3, 1000, merchant: 'OTHER'),
      _tx(4, 9000),
      _tx(5, 50, merchant: 'SMALL'),
    ])[january]!;
    expect(month.topMerchants(2), [
      (name: 'DEMO STORE', minor: 1200, payments: 2),
      (name: 'OTHER', minor: 1000, payments: 1),
    ]);
  });

  test('spentUntil stops at the given day', () {
    final transactions = [
      _tx(1, 100, on: DateTime(2026, 1, 5, 23)),
      _tx(2, 200, on: DateTime(2026, 1, 6)),
      _tx(3, 400, on: february),
    ];
    expect(spentUntil(transactions, (t) => t.ownCategory, january, 5), 100);
    expect(spentUntil(transactions, (t) => t.ownCategory, january, 31), 300);
  });

  group('notification texts', () {
    final now = DateTime(2026, 1, 5, 22);
    final transactions = [
      _tx(1, 64000, category: Category.food),
      _tx(2, 60050, category: Category.fuel),
      _tx(3, 2000),
      _tx(4, 1000, category: Category.health),
      _tx(5, 500000, category: Category.investments),
      _tx(6, 1299, currency: 'USD'),
      _tx(7, 70000, on: DateTime(2026, 1, 4, 23, 59), category: Category.food),
      _tx(8, 90000, on: DateTime(2026, 1, 6), category: Category.food),
    ];
    Category? categoryOf(SavedTransaction t) => t.ownCategory;

    test('describe the day and the month up to it', () {
      expect(todayText(transactions, categoryOf, now), (
        title: '₹1,271 spent today',
        text: '₹1,971 so far in January',
      ));
      expect(reportText(transactions, categoryOf, now, now), (
        title: '₹1,271 spent today',
        text:
            '4 payments · Food and dining ₹640 · Fuel ₹601 · Not sorted ₹20 · 1 more\n'
            'Also USD 12.99\n₹1,971 so far in January',
      ));
    });

    test('give the widget a bubble for each of the largest categories', () {
      final widget = widgetContent(transactions, categoryOf, now);
      expect((widget.amount, widget.month), ('₹1,271', '₹1,971 in January'));
      expect(widget.bubbles.map((b) => b.weight), [64000, 60050, 2000, 1000]);
      expect(widget.bubbles.map((b) => b.isClear), [false, false, true, false]);
      final empty = widgetContent(const [], categoryOf, now);
      expect(empty.amount, '₹0');
      expect(empty.bubbles.every((b) => b.isClear && b.icon == 0), isTrue);
    });

    test('say yesterday when the report is shown after midnight', () {
      expect(
        reportText(transactions, categoryOf, now, DateTime(2026, 1, 6, 0, 5)).title,
        '₹1,271 spent yesterday',
      );
    });

    test('cover days without spending or with more refunds', () {
      expect(todayText(const [], categoryOf, now).title, 'Nothing spent today');
      expect(reportText(const [], categoryOf, now, now).text, '₹0 so far in January');
      expect(todayText([_refund(1, 20000)], categoryOf, now).title, '₹200 refunded today');
    });
  });
}
