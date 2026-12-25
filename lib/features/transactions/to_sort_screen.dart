import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../parsing/categorise.dart';
import '../../ui/app_colors.dart';
import '../../ui/app_page.dart';
import '../../ui/app_theme.dart';
import '../../ui/bubble_field.dart';
import '../../ui/glass.dart';
import '../../ui/springs.dart';
import '../notice.dart';
import 'category_picker.dart';
import 'transaction_format.dart';
import 'transaction_list_controller.dart';

/// Payments that the owner hasn't sorted, one merchant at a time so that one choice can sort many.
/// Tapping a bubble drops the payment into that category.
class ToSortScreen extends StatefulWidget {
  const ToSortScreen({super.key, required this.controller});

  final TransactionListController controller;

  @override
  State<ToSortScreen> createState() => _ToSortScreenState();
}

class _ToSortScreenState extends State<ToSortScreen> with TickerProviderStateMixin {
  late final _drop = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
  late final _arrive = AnimationController(vsync: this, duration: const Duration(milliseconds: 820))
    ..forward();
  final _card = GlobalKey();

  /// Merchants to ask about later in this visit.
  final _skipped = <Object>{};

  /// From the card to the bubble that takes it.
  Offset _flight = Offset.zero;
  bool _busy = false;

  TransactionListController get controller => widget.controller;

  @override
  void dispose() {
    _drop.dispose();
    _arrive.dispose();
    super.dispose();
  }

  Object _keyOf(UnsortedGroup group) => group.merchantKey ?? group.transactions.first.id;

  UnsortedGroup? get _current {
    final groups = controller.toSort;
    return groups.where((group) => !_skipped.contains(_keyOf(group))).firstOrNull ??
        groups.firstOrNull;
  }

  void _skip(UnsortedGroup group) {
    setState(() {
      _skipped.add(_keyOf(group));
      // After the last one, start again with those that were skipped.
      if (controller.toSort.every((group) => _skipped.contains(_keyOf(group)))) _skipped.clear();
    });
    _arrive.forward(from: 0);
  }

  Future<void> _sort(UnsortedGroup group, Category category, {Offset? to}) async {
    if (_busy) return;
    _busy = true;
    final box = _card.currentContext?.findRenderObject() as RenderBox?;
    if (box != null) {
      _flight =
          (to ?? box.localToGlobal(box.size.bottomCenter(const Offset(0, 200)))) -
          box.localToGlobal(box.size.center(Offset.zero));
    }
    await _drop.forward(from: 0);
    unawaited(HapticFeedback.mediumImpact());
    try {
      await controller.sortGroup(group, category);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        _drop.value = 0;
        _arrive.forward(from: 0);
      }
    }
  }

  Future<void> _chooseOther(UnsortedGroup group) async {
    final choice = await pickCategory(
      context,
      title: group.title,
      selected: group.suggested,
      guesses: group.suggestion?.guesses ?? const [],
    );
    if (choice != null && mounted) await _sort(group, choice.category);
  }

  /// The model's guesses, then the owner's usual categories.
  List<Category> _offers(UnsortedGroup group) => {
    ?group.suggested,
    ...?group.suggestion?.guesses,
    ...controller.usualCategories,
  }.take(3).toList();

  @override
  Widget build(BuildContext context) => AppPage(
    ground: Ground.sorting,
    bar: const PageBar(),
    body: ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final group = _current;
        if (group == null) {
          return const Notice(title: 'Everything is sorted', text: 'Every payment has a category.');
        }
        return _buildGroup(context, group);
      },
    ),
  );

  Widget _buildGroup(BuildContext context, UnsortedGroup group) {
    final colors = AppColors.of(context);
    final safe = MediaQuery.paddingOf(context);
    final count = controller.toSort.length;
    final offers = _offers(group);
    return Stack(
      children: [
        Positioned(
          top: safe.top + pageTop,
          left: 72,
          right: 72,
          height: 48,
          child: Center(
            child: Semantics(header: true, child: Text('$count to sort', style: AppText.row)),
          ),
        ),
        Positioned.fill(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final radius = (constraints.maxWidth * 0.148).clamp(44.0, 70.0);
              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  16,
                  safe.top + pageTopUnderBar + constraints.maxHeight * 0.07,
                  16,
                  safe.bottom + 24,
                ),
                child: Column(
                  children: [
                    AnimatedBuilder(
                      animation: Listenable.merge([_drop, _arrive]),
                      builder: (_, child) => _placeCard(child!),
                      child: _GroupCard(key: _card, group: group),
                    ),
                    SizedBox(height: constraints.maxHeight * 0.05),
                    Text(
                      group.suggested == null
                          ? 'Where does it belong?'
                          : 'Suggested: ${group.suggested!.label}',
                      textAlign: TextAlign.center,
                      style: AppText.row.copyWith(color: colors.soft),
                    ),
                    SizedBox(height: constraints.maxHeight * 0.05),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        for (final (index, category) in offers.indexed)
                          Padding(
                            padding: EdgeInsets.only(top: index == 1 ? 34 : 0),
                            child: Builder(
                              builder: (context) => Pressable(
                                scale: 0.86,
                                onTap: () {
                                  final box = context.findRenderObject()! as RenderBox;
                                  _sort(
                                    group,
                                    category,
                                    to: box.localToGlobal(box.size.center(Offset.zero)),
                                  );
                                },
                                child: ScaleTransition(
                                  // One after another.
                                  scale: _arrive.drive(
                                    Tween(begin: 0.55, end: 1.0).chain(
                                      CurveTween(
                                        curve: Interval(
                                          index * 0.1,
                                          0.8 + index * 0.1,
                                          curve: lively,
                                        ),
                                      ),
                                    ),
                                  ),
                                  child: GlassBubble(
                                    key: ValueKey(category),
                                    radius: radius,
                                    color: category.color,
                                    icon: category.icon,
                                    name: category.label,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: constraints.maxHeight * 0.07),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 8,
                      children: [
                        if (count > 1) PillButton('Skip', onPressed: () => _skip(group)),
                        Flexible(
                          child: PillButton('All categories', onPressed: () => _chooseOther(group)),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _placeCard(Widget card) {
    final drop = Curves.easeInCubic.transform(_drop.value);
    final arrive = bouncy.transform(_arrive.value);
    return Transform.translate(
      offset: _flight * drop + Offset(0, (1 - arrive) * -60),
      child: Transform.scale(
        scale: (1 - drop * 0.94) * (0.9 + 0.1 * arrive),
        child: Opacity(
          opacity: ((_arrive.value * 4).clamp(0.0, 1.0) * (1 - ((drop - 0.6) / 0.4).clamp(0, 1)))
              .clamp(0, 1),
          child: card,
        ),
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({super.key, required this.group});

  final UnsortedGroup group;

  @override
  Widget build(BuildContext context) {
    final latest = group.transactions.first;
    final count = group.transactions.length;
    final date = formatDate(latest.occurredAt);
    return SizedBox(
      width: double.infinity,
      child: Glass(
        radius: 32,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
        child: Column(
          children: [
            Text(
              group.title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppText.heading,
            ),
            FittedBox(
              child: Text(
                formatMoney(latest.amountMinor, latest.currency),
                style: AppText.pageAmount.copyWith(fontSize: 42),
              ),
            ),
            Text(
              count == 1 ? date : 'Latest of $count payments · $date',
              textAlign: TextAlign.center,
              style: AppText.body.copyWith(color: AppColors.of(context).soft),
            ),
          ],
        ),
      ),
    );
  }
}
