import 'package:material_ui/material_ui.dart';

import '../../data/app_database.dart';
import '../../parsing/categorise.dart';
import '../../sms/sms_reader.dart';
import '../accounts/account_filter_bar.dart';
import '../transactions/category_picker.dart';
import '../transactions/transaction_format.dart';
import '../transactions/transaction_list_controller.dart';
import '../transactions/transactions_body.dart';
import 'category_transactions_screen.dart';
import 'month_chart.dart';
import 'spending_summary.dart';

/// Spending for one month.
class OverviewScreen extends StatefulWidget {
  const OverviewScreen({
    super.key,
    required this.reader,
    required this.database,
    required this.controller,
  });

  final SmsReader reader;
  final AppDatabase database;
  final TransactionListController controller;

  @override
  State<OverviewScreen> createState() => _OverviewScreenState();
}

class _OverviewScreenState extends State<OverviewScreen> {
  static const _chartMonths = 6;

  /// Null follows the current month, even when the app stays open into a new one.
  DateTime? _chosenMonth;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Overview')),
    body: TransactionsBody(
      controller: widget.controller,
      builder: (context, _) => _buildContent(context, widget.controller.filteredTransactions),
    ),
  );

  Widget _buildContent(BuildContext context, List<SavedTransaction> transactions) {
    final now = DateTime.now();
    final currentMonth = monthOf(now);
    final months = summariseMonths(transactions, widget.controller.categoryOf);
    final month = _chosenMonth ?? currentMonth;
    final summary = months[month] ?? MonthSummary();
    final oldest = months.keys.fold(currentMonth, (a, b) => b.isBefore(a) ? b : a);

    // The chart stays on the latest months until an older one is chosen.
    final isRecent = month.isAfter(_addMonths(currentMonth, -_chartMonths));
    final chartEnd = isRecent ? currentMonth : month;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        AccountFilterBar(controller: widget.controller),
        _MonthSwitcher(
          month: month,
          onPrevious: month.isAfter(oldest) ? () => _choose(_addMonths(month, -1)) : null,
          onNext: month.isBefore(currentMonth) ? () => _choose(_addMonths(month, 1)) : null,
        ),
        _Total(
          summary: summary,
          account: widget.controller.accountFilterLabel,
          comparison: _compare(transactions, months, month, now),
        ),
        _Heading(isRecent ? 'Last 6 months' : '6 months to ${shortMonth(month)} ${month.year}'),
        MonthChart(
          selected: month,
          totals: {
            for (var i = _chartMonths - 1; i >= 0; i--)
              _addMonths(chartEnd, -i): months[_addMonths(chartEnd, -i)]?.spent ?? 0,
          },
          onSelected: _choose,
        ),
        if (summary.byCategory.isNotEmpty) ...[
          const _Heading('By category'),
          _CategoryBars(
            totals: summary.byCategory,
            onTap: (category) => _openCategory(month, category),
          ),
        ],
        if (summary.topMerchants(5) case final merchants when merchants.isNotEmpty) ...[
          const _Heading('Top merchants'),
          for (final merchant in merchants)
            _AmountRow(
              title: merchant.name,
              subtitle: merchant.payments == 1 ? '1 payment' : '${merchant.payments} payments',
              amount: formatTotal(merchant.minor),
            ),
        ],
        if (summary.invested != 0 ||
            summary.received != 0 ||
            summary.withdrawn != 0 ||
            summary.foreign.isNotEmpty) ...[
          const _Heading('Not in the total'),
          if (summary.invested != 0)
            _AmountRow(
              title: Category.investments.label,
              subtitle: 'Tap to see the payments',
              amount: formatTotal(summary.invested),
              onTap: () => _openCategory(month, Category.investments),
            ),
          if (summary.received != 0)
            _AmountRow(title: 'Money received', amount: formatTotal(summary.received)),
          if (summary.withdrawn != 0)
            _AmountRow(title: 'ATM withdrawals', amount: formatTotal(summary.withdrawn)),
          for (final MapEntry(key: currency, value: minor) in summary.foreign.entries)
            _AmountRow(title: 'Spent in $currency', amount: formatTotal(minor, currency)),
        ],
        if (_describeSuggestions() case final text?) ...[
          const _Heading('Category suggestions'),
          Text(text),
        ],
      ],
    );
  }

  /// Null while the model is loading.
  String? _describeSuggestions() {
    if (widget.controller.suggesterState == SuggesterState.unavailable) {
      return 'Suggestions don’t work on this phone, so the app asks about every new merchant.';
    }
    final accuracy = widget.controller.suggestionAccuracy;
    if (accuracy == null) return null;
    final (:choices, :suggested, :right) = accuracy;
    if (choices < 10) {
      return 'The app learns from the merchants you sort. After 10, you’ll see how often its '
          'suggestions are right.';
    }
    return 'Tested on the $choices merchants you sorted: it would have suggested a category for '
        '$suggested and been right about $right. It asks about the rest.';
  }

  DateTime _addMonths(DateTime month, int count) => DateTime(month.year, month.month + count);

  void _choose(DateTime month) =>
      setState(() => _chosenMonth = month == monthOf(DateTime.now()) ? null : month);

  /// Compares a month that isn't over with the same days of the month before.
  String? _compare(
    List<SavedTransaction> transactions,
    Map<DateTime, MonthSummary> months,
    DateTime month,
    DateTime now,
  ) {
    final previous = _addMonths(month, -1);
    if (!months.containsKey(previous)) return null;
    final isCurrent = month == monthOf(now);
    final before = isCurrent
        ? spentUntil(transactions, widget.controller.categoryOf, previous, now.day)
        : months[previous]!.spent;
    final difference = (months[month]?.spent ?? 0) - before;
    final name = shortMonth(previous);
    final reference = isCurrent ? 'by this day in $name' : 'in $name';
    if (difference == 0) return 'Same as $reference';
    return '${formatTotal(difference.abs())} ${difference > 0 ? 'more' : 'less'} than $reference';
  }

  void _openCategory(DateTime month, Category? category) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => CategoryTransactionsScreen(
        month: month,
        category: category,
        reader: widget.reader,
        database: widget.database,
        controller: widget.controller,
      ),
    ),
  );
}

class _MonthSwitcher extends StatelessWidget {
  const _MonthSwitcher({required this.month, required this.onPrevious, required this.onNext});

  final DateTime month;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconButton(
        onPressed: onPrevious,
        tooltip: 'Previous month',
        icon: const Icon(Icons.chevron_left),
      ),
      Expanded(
        child: Text(
          '${shortMonth(month)} ${month.year}',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      IconButton(onPressed: onNext, tooltip: 'Next month', icon: const Icon(Icons.chevron_right)),
    ],
  );
}

class _Total extends StatelessWidget {
  const _Total({required this.summary, required this.account, required this.comparison});

  final MonthSummary summary;

  /// Null when the total is for all accounts.
  final String? account;
  final String? comparison;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final review = summary.needsReview;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        spacing: 4,
        children: [
          Text(
            account == null ? 'Total spent' : 'Total spent · $account',
            style: muted,
            textAlign: TextAlign.center,
          ),
          FittedBox(child: Text(formatTotal(summary.spent), style: theme.textTheme.displaySmall)),
          if (comparison != null) Text(comparison!, style: muted, textAlign: TextAlign.center),
          if (review > 0)
            Text(
              review == 1 ? 'Includes 1 that needs review' : 'Includes $review that need review',
              style: TextStyle(color: theme.colorScheme.error),
            ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 8),
    child: Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    ),
  );
}

/// One hue for every bar, because length shows the amount and the label names the category.
class _CategoryBars extends StatelessWidget {
  const _CategoryBars({required this.totals, required this.onTap});

  final Map<Category?, int> totals;
  final void Function(Category?) onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final sorted = totals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final largest = sorted.first.value;
    return Column(
      children: [
        for (final MapEntry(key: category, value: minor) in sorted)
          InkWell(
            onTap: () => onTap(category),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                spacing: 12,
                children: [
                  Icon(category?.icon ?? Icons.label_outline, color: colors.onSurfaceVariant),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 6,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(category?.label ?? 'Not sorted')),
                            Text(formatTotal(minor)),
                          ],
                        ),
                        // Refunds can make a category negative, which has no bar.
                        FractionallySizedBox(
                          widthFactor: largest <= 0 ? 0 : (minor / largest).clamp(0.0, 1.0),
                          child: Container(
                            height: 8,
                            decoration: BoxDecoration(
                              color: colors.primary,
                              borderRadius: const BorderRadius.horizontal(
                                right: Radius.circular(4),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: colors.onSurfaceVariant),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({required this.title, required this.amount, this.subtitle, this.onTap});

  final String title;
  final String? subtitle;
  final String amount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    onTap: onTap,
    title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
    subtitle: subtitle == null ? null : Text(subtitle!),
    trailing: Text(amount, style: Theme.of(context).textTheme.bodyLarge),
  );
}
