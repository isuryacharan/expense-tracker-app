import 'package:material_ui/material_ui.dart';

import '../../data/app_database.dart';
import '../../parsing/categorise.dart';
import '../../parsing/parsed_transaction.dart';
import '../../sms/sms_reader.dart';
import '../../ui/app_colors.dart';
import '../../ui/app_icons.dart';
import '../../ui/app_page.dart';
import '../../ui/app_theme.dart';
import '../../ui/glass.dart';
import '../../ui/springs.dart';
import 'cash_entry_screen.dart';
import 'transaction_detail_screen.dart';
import 'transaction_format.dart';
import 'transaction_list_controller.dart';

/// A scrolling list of transactions, with one panel per day. Tapping one opens it.
class TransactionRows extends StatefulWidget {
  const TransactionRows({
    super.key,
    required this.transactions,
    required this.reader,
    required this.database,
    required this.controller,
    this.header = const [],
    this.top = pageTop,
    this.showAccount = true,
    this.panelColor,
    this.selectedIds,
    this.onToggle,
  });

  final List<SavedTransaction> transactions;
  final SmsReader reader;
  final AppDatabase database;
  final TransactionListController controller;

  /// Scrolls away with the rows.
  final List<Widget> header;

  /// Space between the status bar and the first item.
  final double top;
  final bool showAccount;

  /// Replaces the see-through glass, for a page with a strong colour.
  final Color? panelColor;

  /// Null when not selecting.
  final Set<int>? selectedIds;

  /// Called for a long press, and for a tap while selecting. Null when nothing can be selected.
  final void Function(SavedTransaction)? onToggle;

  @override
  State<TransactionRows> createState() => _TransactionRowsState();
}

/// A day's heading, with all of its [ofDay], when [transaction] is null.
typedef _Item = ({
  DateTime day,
  Iterable<SavedTransaction> ofDay,
  SavedTransaction? transaction,
  bool isFirst,
  bool isLast,
});

class _TransactionRowsState extends State<TransactionRows> {
  List<SavedTransaction>? _groupedFrom;
  List<_Item> _items = const [];

  /// Grouping again on every rebuild would cost too much with thousands of rows.
  List<_Item> _group() {
    final transactions = widget.transactions;
    if (identical(_groupedFrom, transactions)) return _items;
    _groupedFrom = transactions;
    final items = <_Item>[];
    var start = 0;
    while (start < transactions.length) {
      final day = DateUtils.dateOnly(transactions[start].occurredAt);
      var end = start;
      while (end < transactions.length && DateUtils.isSameDay(transactions[end].occurredAt, day)) {
        end++;
      }
      items.add((
        day: day,
        ofDay: transactions.getRange(start, end),
        transaction: null,
        isFirst: false,
        isLast: false,
      ));
      for (var i = start; i < end; i++) {
        items.add((
          day: day,
          ofDay: const [],
          transaction: transactions[i],
          isFirst: i == start,
          isLast: i == end - 1,
        ));
      }
      start = end;
    }
    return _items = items;
  }

  /// Counts the same payments as Overview. Zero when there is only one, because its row says it.
  int _spent(Iterable<SavedTransaction> transactions) {
    final payments = [
      for (final t in transactions)
        if (t.currency == 'INR' &&
            t.needsCategory &&
            widget.controller.categoryOf(t) != Category.investments)
          t.amountMinor,
    ];
    return payments.length < 2 ? 0 : payments.reduce((a, b) => a + b);
  }

  void _open(BuildContext context, SavedTransaction transaction) => Navigator.push<void>(
    context,
    AppRoute(
      transaction.isCashEntry
          ? CashEntryScreen(
              database: widget.database,
              controller: widget.controller,
              entry: transaction,
            )
          : TransactionDetailScreen(
              transaction: transaction,
              reader: widget.reader,
              database: widget.database,
              controller: widget.controller,
            ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final items = _group();
    final safe = MediaQuery.paddingOf(context);
    final header = widget.header;
    final now = DateTime.now();
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        16,
        safe.top + widget.top,
        16,
        safe.bottom + tabsHeight + tabsMargin * 2 + 12,
      ),
      itemCount: header.length + items.length,
      itemBuilder: (context, index) {
        if (index < header.length) return header[index];
        final item = items[index - header.length];
        final transaction = item.transaction;
        if (transaction == null) return _DayHeading(item.day, _spent(item.ofDay), now);
        final selectedIds = widget.selectedIds;
        final onToggle = widget.onToggle;
        return CustomPaint(
          painter: GlassPainter(
            AppColors.of(context),
            radius: 24,
            color: widget.panelColor,
            opensAbove: !item.isFirst,
            opensBelow: !item.isLast,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(
              children: [
                if (!item.isFirst) Container(height: 1, color: AppColors.of(context).line),
                TransactionRow(
                  transaction,
                  category: widget.controller.categoryOf(transaction),
                  isSuggested: widget.controller.isSuggested(transaction),
                  account: widget.showAccount
                      ? (widget.controller.accountOf(transaction)?.label ??
                            (transaction.account == null ? null : '•• ${transaction.account}'))
                      : null,
                  isSelected: selectedIds?.contains(transaction.id),
                  onTap: () =>
                      selectedIds == null ? _open(context, transaction) : onToggle!(transaction),
                  onLongPress: onToggle == null ? null : () => onToggle(transaction),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DayHeading extends StatelessWidget {
  const _DayHeading(this.day, this.spent, this.now);

  final DateTime day;
  final int spent;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    // The ink, because a category's colour can be behind it.
    final style = AppText.small.copyWith(fontSize: 13, fontWeight: FontWeight.w600);
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 20, 6, 8),
      child: Row(
        children: [
          Expanded(
            child: Semantics(header: true, child: Text(formatDay(day, now), style: style)),
          ),
          if (spent > 0)
            Text(
              formatTotal(spent),
              style: style.copyWith(fontFeatures: AppText.amount.fontFeatures),
            ),
        ],
      ),
    );
  }
}

class TransactionRow extends StatelessWidget {
  const TransactionRow(
    this.transaction, {
    super.key,
    required this.category,
    required this.isSuggested,
    required this.account,
    required this.isSelected,
    required this.onTap,
    required this.onLongPress,
  });

  final SavedTransaction transaction;
  final Category? category;
  final bool isSuggested;
  final String? account;

  /// Null when not selecting.
  final bool? isSelected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final category = this.category;
    // Failed payments and own transfers aren't spending, so they stand back.
    final isMuted = transaction.isFailed || transaction.isTransfer;
    final soft = AppText.small.copyWith(color: colors.soft);
    final details = [
      if (transaction.kindLabel != 'Paid') transaction.kindLabel,
      ?account,
    ].join(' · ');
    return Pressable(
      onTap: onTap,
      onLongPress: onLongPress,
      selected: isSelected,
      scale: 0.98,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 58),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            spacing: 12,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                transitionBuilder: (child, animation) =>
                    ScaleTransition(scale: animation, child: child),
                child: isSelected == null
                    ? IconOrb(transaction.iconFor(category), color: _color(category))
                    : SelectionMark(isSelected: isSelected!),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaction.title,
                      style: AppText.row,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (category != null)
                      Text(
                        isSuggested ? '${category.label} · Suggested' : category.label,
                        style: soft,
                      )
                    else if (transaction.needsCategory)
                      Text(
                        'Choose category',
                        style: soft.copyWith(color: colors.ink, fontWeight: FontWeight.w600),
                      ),
                    if (details.isNotEmpty) Text(details, style: soft),
                    if (transaction.needsReview)
                      Text('Needs review', style: soft.copyWith(color: colors.danger)),
                  ],
                ),
              ),
              Text(
                transaction.signedAmount,
                style: AppText.amount.copyWith(
                  color: isMuted ? colors.soft : colors.ink,
                  decoration: transaction.isFailed ? TextDecoration.lineThrough : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _color(Category? category) => category != null || transaction.needsCategory
      ? category.color
      : (transaction.direction == Direction.credit && !transaction.isTransfer
            ? const Color(0xFF2E9E6B)
            : const Color(0xFF8D929E));
}

/// A round tick box.
class SelectionMark extends StatelessWidget {
  const SelectionMark({super.key, required this.isSelected, this.color});

  final bool isSelected;

  /// The ink by default.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final ink = color ?? colors.ink;
    return SizedBox.square(
      dimension: 40,
      child: Center(
        child: AnimatedScale(
          scale: isSelected ? 1 : 0.86,
          duration: const Duration(milliseconds: 600),
          curve: lively,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected ? ink : ink.withValues(alpha: 0),
              border: Border.all(color: isSelected ? ink : ink.withValues(alpha: 0.4), width: 1.8),
            ),
            child: isSelected
                ? Icon(
                    AppIcons.checkBold,
                    size: 14,
                    color: ink.computeLuminance() > 0.5 ? Colors.black : Colors.white,
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

extension on SavedTransaction {
  IconData iconFor(Category? category) => switch (kind) {
    _ when isTransfer => AppIcons.arrowsLeftRightBold,
    TransactionKind.failed => AppIcons.prohibitBold,
    _ when category != null => category.icon,
    TransactionKind.refund || TransactionKind.reversal => AppIcons.arrowUUpLeftBold,
    TransactionKind.cashWithdrawal => AppIcons.money,
    _ when direction == Direction.credit => AppIcons.arrowDownLeftBold,
    _ => category.icon,
  };
}
