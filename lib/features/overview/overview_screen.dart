import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../data/app_database.dart';
import '../../parsing/categorise.dart';
import '../../sms/sms_reader.dart';
import '../../ui/app_colors.dart';
import '../../ui/app_icons.dart';
import '../../ui/app_page.dart';
import '../../ui/app_sheet.dart';
import '../../ui/app_theme.dart';
import '../../ui/bubble_field.dart';
import '../../ui/glass.dart';
import '../../ui/rolling_amount.dart';
import '../accounts/account_filter_bar.dart';
import '../notifications/notification_controller.dart';
import '../notifications/notification_sheet.dart';
import '../transactions/transaction_format.dart';
import '../transactions/transaction_list_controller.dart';
import '../transactions/transactions_body.dart';
import 'category_transactions_screen.dart';
import 'month_chart.dart';
import 'spending_summary.dart';

/// Spending for one month: a bubble for each category, and a drawer with the details.
class OverviewScreen extends StatefulWidget {
  const OverviewScreen({
    super.key,
    required this.reader,
    required this.database,
    required this.controller,
    required this.notifications,
  });

  final SmsReader reader;
  final AppDatabase database;
  final TransactionListController controller;
  final NotificationController notifications;

  @override
  State<OverviewScreen> createState() => _OverviewScreenState();
}

class _OverviewScreenState extends State<OverviewScreen> with SingleTickerProviderStateMixin {
  static const _chartMonths = 6;
  static const _headerHeight = 200.0;

  /// The part of the drawer that always shows: its handle and the chart.
  static const _peekHeight = 128.0;
  static const _overhang = 40.0;

  final _drawer = DraggableScrollableController();

  /// 0 while the drawer only peeks out, 1 when it is open.
  final _opened = ValueNotifier<double>(0);

  /// Runs when the drawer reaches an end, which it can't pass by itself.
  late final _knock = AnimationController(vsync: this, duration: const Duration(milliseconds: 620));
  double _knockSize = 0;

  /// Null follows the current month, even when the app stays open into a new one.
  DateTime? _chosenMonth;

  @override
  void dispose() {
    _knock.dispose();
    _drawer.dispose();
    _opened.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: _opened,
    // Back closes the drawer first, but only while this tab shows.
    builder: (context, opened, child) => PopScope(
      canPop: opened < 0.1 || !TickerMode.valuesOf(context).enabled,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _moveDrawer(0);
      },
      child: child!,
    ),
    child: TransactionsBody(
      controller: widget.controller,
      // The drawer's scrolling isn't a pull.
      canPull: false,
      builder: (context, _) => _buildContent(context, widget.controller.filteredTransactions),
    ),
  );

  Widget _buildContent(BuildContext context, List<SavedTransaction> transactions) {
    final now = DateTime.now();
    final currentMonth = monthOf(now);
    final months = summariseMonths(transactions, widget.controller.categoryOf);
    final month = _chosenMonth ?? currentMonth;
    final summary = months[month] ?? SpendingSummary();
    final oldest = months.keys.fold(currentMonth, (a, b) => b.isBefore(a) ? b : a);
    final safe = MediaQuery.paddingOf(context);
    final colors = AppColors.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final sheet = constraints.maxHeight + _overhang;
        final peek = min(
          0.6,
          (_peekHeight + tabsHeight + tabsMargin * 2 + safe.bottom + _overhang) / sheet,
        );
        final open = max(peek + 0.1, 1 - (safe.top + 14) / sheet);
        return Stack(
          children: [
            Positioned(
              top: safe.top + _headerHeight,
              left: 0,
              right: 0,
              bottom: sheet * peek - _overhang + 6,
              child: summary.byCategory.isEmpty
                  ? Center(
                      child: Text(
                        'Nothing spent this month.',
                        style: AppText.body.copyWith(color: AppColors.of(context).soft),
                      ),
                    )
                  : BubbleField(
                      bubbles: _bubbles(summary),
                      onOpen: (bubble, center, radius) => _openCategory(
                        month,
                        bubble.id as Category?,
                        from: (center: center, radius: radius),
                      ),
                    ),
            ),
            Positioned(
              top: safe.top + pageTop,
              left: 16,
              right: 16,
              child: ValueListenableBuilder(
                valueListenable: _opened,
                builder: (_, opened, child) => IgnorePointer(
                  ignoring: opened > 0.6,
                  child: Opacity(opacity: (1 - opened * 1.5).clamp(0, 1), child: child),
                ),
                child: _Header(
                  month: month,
                  now: now,
                  summary: summary,
                  spentToday: month == currentMonth
                      ? summariseDay(transactions, widget.controller.categoryOf, now).spent
                      : null,
                  controller: widget.controller,
                  onNotifications: () => showNotificationSheet(
                    context,
                    widget.notifications,
                    onOpenSettings: widget.reader.openAppSettings,
                  ),
                  comparison: _compare(transactions, months, month, now),
                  onPrevious: month.isAfter(oldest) ? () => _choose(_addMonths(month, -1)) : null,
                  onNext: month.isBefore(currentMonth) ? () => _choose(_addMonths(month, 1)) : null,
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              // Its lower corners stay below the screen.
              bottom: -_overhang,
              child: NotificationListener<DraggableScrollableNotification>(
                onNotification: (notification) {
                  _onDrawerMoved((notification.extent - peek) / (open - peek));
                  return false;
                },
                child: AnimatedBuilder(
                  animation: _knock,
                  builder: (_, child) => Transform.translate(
                    offset: Offset(0, _knock.isAnimating ? _knockOffset : 0),
                    child: child,
                  ),
                  child: DraggableScrollableSheet(
                    controller: _drawer,
                    initialChildSize: peek,
                    minChildSize: peek,
                    maxChildSize: open,
                    snap: true,
                    builder: (context, scroll) => ValueListenableBuilder(
                      valueListenable: _opened,
                      builder: (_, opened, child) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        // Only blurs once there are bubbles behind it.
                        child: Glass(
                          radius: 34,
                          blur: true,
                          isBlurring: opened > 0.01,
                          // Denser when raised, so the bubbles behind don't disturb the text.
                          color: Color.lerp(
                            colors.fill,
                            colors.surface.withValues(alpha: 0.84),
                            opened,
                          ),
                          child: child!,
                        ),
                      ),
                      child: ListView(
                        controller: scroll,
                        physics: const ClampingScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(
                          16,
                          0,
                          16,
                          tabsHeight + tabsMargin * 2 + safe.bottom + 12 + _overhang,
                        ),
                        children: _details(month, currentMonth, months, summary, open),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _onDrawerMoved(double extent) {
    final opened = extent.clamp(0.0, 1.0);
    final before = _opened.value;
    _opened.value = opened;
    if (opened == before || (opened > 0.001 && opened < 0.999)) return;
    _knockSize = opened > 0.5 ? -9 : 9;
    _knock.forward(from: 0);
  }

  /// A swing that dies down.
  double get _knockOffset => _knockSize * exp(-4.5 * _knock.value) * sin(_knock.value * pi * 3);

  void _moveDrawer(double size) =>
      _drawer.animateTo(size, duration: const Duration(milliseconds: 520), curve: appCurve);

  List<BubbleData> _bubbles(SpendingSummary summary) => [
    for (final MapEntry(key: category, value: minor) in _sorted(summary.byCategory))
      BubbleData(
        id: category,
        name: category.name,
        amount: formatRounded(minor),
        label: '${category.name}, ${formatTotal(minor)}',
        icon: category.icon,
        color: category.color,
        weight: minor,
        isClear: category == null,
      ),
  ];

  List<MapEntry<Category?, int>> _sorted(Map<Category?, int> totals) =>
      totals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

  List<Widget> _details(
    DateTime month,
    DateTime currentMonth,
    Map<DateTime, SpendingSummary> months,
    SpendingSummary summary,
    double open,
  ) {
    // The chart stays on the latest months until an older one is chosen.
    final isRecent = month.isAfter(_addMonths(currentMonth, -_chartMonths));
    final chartEnd = isRecent ? currentMonth : month;
    return [
      Semantics(
        button: true,
        label: 'Details for this month',
        excludeSemantics: true,
        child: GestureDetector(
          key: const Key('drawer handle'),
          behavior: HitTestBehavior.opaque,
          onTap: () => _moveDrawer(_opened.value > 0.5 ? 0 : open),
          child: const Padding(padding: EdgeInsets.fromLTRB(0, 9, 0, 9), child: Grabber()),
        ),
      ),
      MonthChart(
        selected: month,
        totals: {
          for (var i = _chartMonths - 1; i >= 0; i--)
            _addMonths(chartEnd, -i): months[_addMonths(chartEnd, -i)]?.spent ?? 0,
        },
        onSelected: _choose,
      ),
      if (!isRecent)
        Text(
          '6 months to ${shortMonth(month)} ${month.year}',
          textAlign: TextAlign.center,
          style: AppText.small.copyWith(color: AppColors.of(context).soft),
        ),
      // Out of sight behind the tabs until the drawer opens.
      ValueListenableBuilder(
        valueListenable: _opened,
        builder: (_, opened, child) => Opacity(opacity: (opened * 5).clamp(0, 1), child: child),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: _lists(month, summary),
        ),
      ),
    ];
  }

  List<Widget> _lists(DateTime month, SpendingSummary summary) => [
    if (summary.byCategory.isNotEmpty) ...[
      const SectionHeading('By category'),
      for (final MapEntry(key: category, value: minor) in _sorted(summary.byCategory))
        _AmountRow(
          leading: IconOrb(category.icon, color: category.color),
          title: category.name,
          amount: formatTotal(minor),
          onTap: () => _openCategory(month, category),
        ),
    ],
    if (summary.topMerchants(5) case final merchants when merchants.isNotEmpty) ...[
      const SectionHeading('Top places'),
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
      const SectionHeading('Not in the total'),
      if (summary.invested != 0)
        _AmountRow(
          leading: IconOrb(Category.investments.icon, color: Category.investments.color),
          title: Category.investments.label,
          amount: formatTotal(summary.invested),
          onTap: () => _openCategory(month, Category.investments),
        ),
      if (summary.received != 0)
        _AmountRow(
          leading: const IconOrb(AppIcons.arrowDownLeftBold),
          title: 'Money received',
          amount: formatTotal(summary.received),
        ),
      if (summary.withdrawn != 0)
        _AmountRow(
          leading: const IconOrb(AppIcons.money),
          title: 'ATM withdrawals',
          amount: formatTotal(summary.withdrawn),
        ),
      for (final MapEntry(key: currency, value: minor) in summary.foreign.entries)
        _AmountRow(
          leading: const IconOrb(AppIcons.airplaneTilt),
          title: 'Spent in $currency',
          amount: formatTotal(minor, currency),
        ),
    ],
    if (_describeSuggestions() case final text?) ...[
      const SectionHeading('Category suggestions'),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text(text, style: AppText.body.copyWith(color: AppColors.of(context).soft)),
      ),
    ],
  ];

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
  ({String text, bool? isMore})? _compare(
    List<SavedTransaction> transactions,
    Map<DateTime, SpendingSummary> months,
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
    if (difference == 0) return (text: 'Same as $reference', isMore: null);
    return (
      text:
          '${formatRounded(difference.abs())} ${difference > 0 ? 'more' : 'less'} than $reference',
      isMore: difference > 0,
    );
  }

  void _openCategory(DateTime month, Category? category, {({Offset center, double radius})? from}) {
    final page = CategoryTransactionsScreen(
      month: month,
      category: category,
      reader: widget.reader,
      database: widget.database,
      controller: widget.controller,
    );
    Navigator.push<void>(
      context,
      from == null ? AppRoute(page) : BubbleRoute(page, center: from.center, radius: from.radius),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.month,
    required this.now,
    required this.summary,
    required this.spentToday,
    required this.controller,
    required this.onNotifications,
    required this.comparison,
    required this.onPrevious,
    required this.onNext,
  });

  final DateTime month;
  final DateTime now;
  final SpendingSummary summary;

  /// Null in other months than the current one.
  final int? spentToday;
  final TransactionListController controller;
  final VoidCallback onNotifications;
  final ({String text, bool? isMore})? comparison;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final account = controller.accountFilterLabel;
    final review = summary.needsReview;
    final small = AppText.body.copyWith(fontSize: 13.5, height: 1.3, color: colors.soft);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: 8,
            children: [
              Glass(
                radius: 24,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RoundButton(
                      icon: AppIcons.caretLeftBold,
                      tooltip: 'Previous month',
                      isFlat: true,
                      onPressed: onPrevious,
                    ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 84),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 260),
                        child: Text(
                          monthTitle(month, now),
                          key: ValueKey(month),
                          textAlign: TextAlign.center,
                          style: AppText.row,
                        ),
                      ),
                    ),
                    RoundButton(
                      icon: AppIcons.caretRightBold,
                      tooltip: 'Next month',
                      isFlat: true,
                      onPressed: onNext,
                    ),
                  ],
                ),
              ),
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    Flexible(child: AccountFilterButton(controller: controller)),
                    RoundButton(
                      icon: AppIcons.bellBold,
                      tooltip: 'Notifications',
                      onPressed: onNotifications,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: SizedBox(
              height: 64,
              child: RollingAmount(
                formatRounded(summary.spent),
                semanticsLabel:
                    '${account == null ? 'Total spent' : 'Total spent from $account'}, '
                    '${formatTotal(summary.spent)}',
              ),
            ),
          ),
          if (spentToday case final spentToday?)
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 0, 6, 3),
              child: MergeSemantics(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  spacing: 5,
                  children: [
                    Text(formatRounded(spentToday), style: AppText.amount.copyWith(fontSize: 17)),
                    Text('today', style: small),
                  ],
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              spacing: 6,
              children: [
                if (comparison case final comparison?) ...[
                  if (comparison.isMore case final isMore?)
                    Icon(
                      isMore ? AppIcons.trendUpBold : AppIcons.trendDownBold,
                      size: 17,
                      color: colors.ink,
                    ),
                  Flexible(
                    child: Text(
                      comparison.text,
                      style: small,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                if (review > 0)
                  Text(
                    comparison == null ? '$review to review' : '· $review to review',
                    style: small.copyWith(color: colors.danger),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({
    required this.title,
    required this.amount,
    this.leading,
    this.subtitle,
    this.onTap,
  });

  final String title;
  final Widget? leading;
  final String? subtitle;
  final String amount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: AppRow(
      leading: leading,
      title: title,
      subtitle: subtitle,
      onTap: onTap,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Text(amount, style: AppText.amount),
          if (onTap != null) const RowArrow(),
        ],
      ),
    ),
  );
}
