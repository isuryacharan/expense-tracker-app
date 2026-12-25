import '../../data/app_database.dart';
import '../../parsing/categorise.dart';
import '../../parsing/parsed_transaction.dart';
import '../transactions/transaction_format.dart';

typedef MerchantTotal = ({String name, int minor, int payments});

/// What happened in one month or day. Amounts are in paise and leave out foreign currencies.
class SpendingSummary {
  /// Payments minus refunds, so it can be negative.
  int spent = 0;

  /// The payments in [spent], without refunds.
  int payments = 0;

  /// Paid into investments and savings, minus refunds. Still the owner's money, so not in [spent].
  int invested = 0;
  int received = 0;
  int withdrawn = 0;

  /// Payments minus refunds in other currencies, in hundredths of the unit.
  final foreign = <String, int>{};

  /// Counted payments and refunds that the parser wasn't sure about.
  int needsReview = 0;

  /// The null key is for payments that aren't sorted yet.
  final byCategory = <Category?, int>{};

  /// The payments and refunds behind [byCategory] and [invested], in the order they were given.
  final transactions = <Category?, List<SavedTransaction>>{};

  final _merchants = <String, MerchantTotal>{};

  /// Largest first.
  List<MerchantTotal> topMerchants(int count) =>
      (_merchants.values.where((merchant) => merchant.minor > 0).toList()
            ..sort((a, b) => b.minor.compareTo(a.minor)))
          .take(count)
          .toList();
}

DateTime monthOf(DateTime time) => DateTime(time.year, time.month);

/// Totals for each month that has transactions. A refund counts in the month it arrives.
/// [transactions] must not contain duplicates.
Map<DateTime, SpendingSummary> summariseMonths(
  List<SavedTransaction> transactions,
  Category? Function(SavedTransaction) categoryOf,
) => _summarise(transactions, categoryOf, monthOf);

/// Totals for the day that contains [day].
SpendingSummary summariseDay(
  List<SavedTransaction> transactions,
  Category? Function(SavedTransaction) categoryOf,
  DateTime day,
) {
  final date = _dateOf(day);
  return _summarise(
        transactions,
        categoryOf,
        (time) => _dateOf(time) == date ? date : null,
      )[date] ??
      SpendingSummary();
}

DateTime _dateOf(DateTime time) => DateTime(time.year, time.month, time.day);

/// Leaves out transactions for which [periodOf] returns null.
Map<DateTime, SpendingSummary> _summarise(
  List<SavedTransaction> transactions,
  Category? Function(SavedTransaction) categoryOf,
  DateTime? Function(DateTime time) periodOf,
) {
  final periods = <DateTime, SpendingSummary>{};
  _forEachEffect(transactions, (t, effect, minor) {
    final period = periodOf(t.occurredAt);
    if (period == null) return;
    final summary = periods.putIfAbsent(period, SpendingSummary.new);
    if (t.currency != 'INR') {
      if (effect == _Effect.spending) {
        summary.foreign.update(t.currency, (total) => total + minor, ifAbsent: () => minor);
      }
      return;
    }
    switch (effect) {
      case _Effect.received:
        summary.received += minor;
      case _Effect.withdrawal:
        summary.withdrawn += minor;
      case _Effect.spending:
        final category = categoryOf(t);
        (summary.transactions[category] ??= []).add(t);
        if (category == Category.investments) {
          summary.invested += minor;
          return;
        }
        summary.spent += minor;
        if (minor > 0) summary.payments++;
        if (t.needsReview) summary.needsReview++;
        summary.byCategory.update(category, (total) => total + minor, ifAbsent: () => minor);
        final key = merchantKey(t.merchant);
        if (key == null) return;
        final merchant = summary._merchants[key];
        summary._merchants[key] = (
          name: merchant?.name ?? t.merchant!,
          minor: (merchant?.minor ?? 0) + minor,
          payments: (merchant?.payments ?? 0) + (minor > 0 ? 1 : 0),
        );
    }
  });
  return periods;
}

/// Spending in [month] up to and including [lastDay], to compare a month that isn't over yet.
int spentUntil(
  List<SavedTransaction> transactions,
  Category? Function(SavedTransaction) categoryOf,
  DateTime month,
  int lastDay,
) {
  var spent = 0;
  _forEachEffect(transactions, (t, effect, minor) {
    if (effect == _Effect.spending &&
        t.currency == 'INR' &&
        monthOf(t.occurredAt) == month &&
        t.occurredAt.day <= lastDay &&
        categoryOf(t) != Category.investments) {
      spent += minor;
    }
  });
  return spent;
}

enum _Effect { spending, received, withdrawal }

/// Calls [add] for each transaction that changes a total. Refunds and reversals are negative, and
/// undo whatever the original did: reversing a failed payment changes nothing.
void _forEachEffect(
  List<SavedTransaction> transactions,
  void Function(SavedTransaction transaction, _Effect effect, int minor) add,
) {
  final byId = {for (final t in transactions) t.id: t};
  for (final t in transactions) {
    final isRefund = t.kind == TransactionKind.refund || t.kind == TransactionKind.reversal;
    if (!isRefund) {
      final effect = _effectOf(t);
      if (effect != null) add(t, effect, t.amountMinor);
      continue;
    }
    final original = byId[t.relatedTo];
    final effect = original == null ? _Effect.spending : _effectOf(original);
    if (effect != null) add(t, effect, -t.amountMinor);
  }
}

_Effect? _effectOf(SavedTransaction t) {
  if (t.isTransfer || t.isFailed) return null;
  if (t.direction == Direction.credit) return _Effect.received;
  return t.kind == TransactionKind.cashWithdrawal ? _Effect.withdrawal : _Effect.spending;
}
