import '../../data/app_database.dart';
import '../../notifications/spending_notifications.dart';
import '../../parsing/categorise.dart';
import '../../ui/app_colors.dart';
import '../overview/spending_summary.dart';
import '../transactions/transaction_format.dart';

/// What the fixed notification says.
NotificationText todayText(
  List<SavedTransaction> transactions,
  Category? Function(SavedTransaction) categoryOf,
  DateTime now,
) => (
  title: _headline(summariseDay(transactions, categoryOf, now).spent, 'today'),
  text: _monthSoFar(transactions, categoryOf, now),
);

/// What the daily report says. It can be shown after midnight, when the phone was busy.
NotificationText reportText(
  List<SavedTransaction> transactions,
  Category? Function(SavedTransaction) categoryOf,
  DateTime day,
  DateTime now,
) {
  final summary = summariseDay(transactions, categoryOf, day);
  final categories = summary.byCategory.entries.where((entry) => entry.value > 0).toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  final payments = summary.payments;
  return (
    title: _headline(summary.spent, formatDay(day, now).toLowerCase()),
    text: [
      if (payments > 0)
        [
          payments == 1 ? '1 payment' : '$payments payments',
          for (final MapEntry(key: category, value: minor) in categories.take(3))
            '${category.name} ${formatRounded(minor)}',
          if (categories.length > 3) '${categories.length - 3} more',
        ].join(' · '),
      for (final MapEntry(key: currency, value: minor) in summary.foreign.entries)
        'Also ${formatTotal(minor, currency)}',
      _monthSoFar(transactions, categoryOf, day),
    ].join('\n'),
  );
}

String _headline(int spent, String day) => switch (spent) {
  0 => 'Nothing spent $day',
  < 0 => '${formatRounded(-spent)} refunded $day',
  _ => '${formatRounded(spent)} spent $day',
};

String _monthSoFar(
  List<SavedTransaction> transactions,
  Category? Function(SavedTransaction) categoryOf,
  DateTime day,
) {
  final spent = spentUntil(transactions, categoryOf, monthOf(day), day.day);
  return '${formatRounded(spent)} so far in ${monthTitle(day, day)}';
}
