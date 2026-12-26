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

/// What the home screen widget shows.
WidgetContent widgetContent(
  List<SavedTransaction> transactions,
  Category? Function(SavedTransaction) categoryOf,
  DateTime now,
) {
  final summary = summariseDay(transactions, categoryOf, now);
  final month = spentUntil(transactions, categoryOf, monthOf(now), now.day);
  final categories = _largest(summary).take(5);
  return WidgetContent(
    amount: formatRounded(summary.spent),
    month: '${formatRounded(month)} in ${monthTitle(now, now)}',
    bubbles: [
      for (final MapEntry(key: category, value: minor) in categories)
        (
          color: category.color.toARGB32(),
          isClear: category == null,
          icon: category.icon.codePoint,
          weight: minor,
        ),
      // Empty glass until the first payment.
      if (categories.isEmpty)
        for (final weight in const [10, 4, 2])
          (color: 0xFFFFFFFF, isClear: true, icon: 0, weight: weight),
    ],
  );
}

List<MapEntry<Category?, int>> _largest(SpendingSummary summary) =>
    summary.byCategory.entries.where((entry) => entry.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));

/// What the daily report says. It can be shown after midnight, when the phone was busy.
NotificationText reportText(
  List<SavedTransaction> transactions,
  Category? Function(SavedTransaction) categoryOf,
  DateTime day,
  DateTime now,
) {
  final summary = summariseDay(transactions, categoryOf, day);
  final categories = _largest(summary);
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
