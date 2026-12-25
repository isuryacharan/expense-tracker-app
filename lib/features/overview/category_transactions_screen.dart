import 'package:material_ui/material_ui.dart';

import '../../data/app_database.dart';
import '../../parsing/categorise.dart';
import '../../sms/sms_reader.dart';
import '../../ui/app_colors.dart';
import '../../ui/app_page.dart';
import '../../ui/app_theme.dart';
import '../../ui/rolling_amount.dart';
import '../transactions/merge_selection.dart';
import '../transactions/transaction_format.dart';
import '../transactions/transaction_list_controller.dart';
import '../transactions/transaction_rows.dart';
import 'spending_summary.dart';

/// The payments and refunds behind one category's total for a month, in the chosen account.
class CategoryTransactionsScreen extends StatefulWidget {
  const CategoryTransactionsScreen({
    super.key,
    required this.month,
    required this.category,
    required this.reader,
    required this.database,
    required this.controller,
  });

  final DateTime month;

  /// Null for payments that aren't sorted yet.
  final Category? category;
  final SmsReader reader;
  final AppDatabase database;
  final TransactionListController controller;

  @override
  State<CategoryTransactionsScreen> createState() => _CategoryTransactionsScreenState();
}

class _CategoryTransactionsScreenState extends State<CategoryTransactionsScreen>
    with MergeSelection {
  @override
  AppDatabase get database => widget.database;
  @override
  TransactionListController get controller => widget.controller;
  DateTime get month => widget.month;
  Category? get category => widget.category;

  late final _entrance = CurvedAnimation(
    parent: ModalRoute.of(context)?.animation ?? kAlwaysCompleteAnimation,
    curve: const Interval(0.35, 1, curve: Curves.easeOut),
  );

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final summary = summariseMonths(
        controller.filteredTransactions,
        controller.categoryOf,
      )[month];
      final transactions = summary?.transactions[category] ?? const [];
      return buildSelectionScope(
        child: AppPage(
          background: _CategoryGround(category, _entrance),
          hasDarkTop: category != null,
          bar: selectedIds != null
              ? buildSelectionBar()
              : PageBar(actions: [if (transactions.length > 1) buildSelectButton()]),
          body: FadeTransition(
            opacity: _entrance,
            child: TransactionRows(
              transactions: transactions,
              reader: widget.reader,
              database: database,
              controller: controller,
              selectedIds: selectedIds,
              onToggle: toggleSelected,
              top: pageTopUnderBar,
              // Dark text needs a light panel where the colour shows.
              panelColor: AppColors.of(context).isDark
                  ? null
                  : AppColors.of(context).surface.withValues(alpha: 0.9),
              header: [
                _Header(
                  category: category,
                  month: month,
                  minor:
                      summary?.byCategory[category] ??
                      (category == Category.investments ? summary?.invested : null) ??
                      0,
                  count: transactions.length,
                ),
                if (transactions.isEmpty) const Center(child: Text('Nothing here any more.')),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// The category's colour, fading into the page.
class _CategoryGround extends StatelessWidget {
  const _CategoryGround(this.category, this.entrance);

  final Category? category;
  final Animation<double> entrance;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final color = category.color;
    final top = Color.lerp(color, Colors.black, colors.isDark ? 0.24 : 0.08)!;
    final height = MediaQuery.sizeOf(context).height;
    final safeTop = MediaQuery.paddingOf(context).top;
    // In light mode it ends with the header, because the rows below have dark text.
    final stops = colors.isDark
        ? const [0.0, 0.22, 0.6]
        : [0.0, (safeTop + 202) / height, (safeTop + 308) / height];
    return Stack(
      fit: StackFit.expand,
      children: [
        const GroundView(Ground.overview),
        if (category != null) ...[
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [top, top.withValues(alpha: 0.92), top.withValues(alpha: 0)],
                stops: stops,
              ),
            ),
          ),
          // All colour while the bubble grows, so that it keeps its look until it is the page.
          FadeTransition(
            opacity: ReverseAnimation(entrance),
            child: ColoredBox(color: top),
          ),
        ],
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.category,
    required this.month,
    required this.minor,
    required this.count,
  });

  final Category? category;
  final DateTime month;
  final int minor;
  final int count;

  @override
  Widget build(BuildContext context) {
    final color = category == null ? AppColors.of(context).ink : Colors.white;
    return DefaultTextStyle.merge(
      style: TextStyle(color: color),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 0, 6, 34),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(category.icon, size: 34, color: color),
            const SizedBox(height: 10),
            Semantics(header: true, child: Text(category.name, style: AppText.heading)),
            RollingAmount(formatTotal(minor), style: AppText.pageAmount),
            Text(
              '${count == 1 ? '1 payment' : '$count payments'} in '
              '${monthTitle(month, DateTime.now())}',
              style: AppText.body,
            ),
          ],
        ),
      ),
    );
  }
}
