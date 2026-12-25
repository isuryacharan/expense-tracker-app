import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../ui/app_colors.dart';
import '../../ui/app_theme.dart';
import '../../ui/glass.dart';
import '../../ui/springs.dart';
import '../transactions/transaction_format.dart';

/// One column per month. The selected month stands out, and tapping another selects it.
class MonthChart extends StatelessWidget {
  const MonthChart({
    super.key,
    required this.totals,
    required this.selected,
    required this.onSelected,
  });

  /// Paise by month, oldest first.
  final Map<DateTime, int> totals;
  final DateTime selected;
  final void Function(DateTime month) onSelected;

  static const _columnHeight = 54.0;

  @override
  Widget build(BuildContext context) {
    final largest = totals.values.fold(0, (a, b) => b > a ? b : a);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Row(
        children: [
          for (final MapEntry(key: month, value: minor) in totals.entries)
            Expanded(child: _buildColumn(context, month, minor, largest)),
        ],
      ),
    );
  }

  Widget _buildColumn(BuildContext context, DateTime month, int minor, int largest) {
    final colors = AppColors.of(context);
    final isSelected = month == selected;
    // Refunds can make a month negative, which has no column.
    final height = largest <= 0 || minor <= 0 ? 3.0 : 3 + (_columnHeight - 3) * minor / largest;
    const duration = Duration(milliseconds: 600);
    return Semantics(
      label: '${shortMonth(month)} ${month.year}, ${formatTotal(minor)}',
      excludeSemantics: true,
      button: true,
      selected: isSelected,
      onTap: () => onSelected(month),
      child: Pressable(
        onTap: () => onSelected(month),
        child: Column(
          children: [
            AnimatedOpacity(
              opacity: isSelected ? 1 : 0,
              duration: duration,
              curve: appCurve,
              child: Text(
                formatCompact(minor),
                style: AppText.amount.copyWith(fontSize: 12, color: colors.ink),
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(
              height: _columnHeight,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: TweenAnimationBuilder(
                  tween: Tween(end: height),
                  duration: const Duration(milliseconds: 800),
                  curve: bouncy,
                  // The spring can pass the end, but a column can't be shorter than nothing.
                  builder: (_, height, child) => SizedBox(height: max(2, height), child: child),
                  child: AnimatedContainer(
                    duration: duration,
                    curve: appCurve,
                    width: 38,
                    decoration: BoxDecoration(
                      color: colors.ink.withValues(alpha: isSelected ? 1 : 0.14),
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 4),
              child: Text(
                shortMonth(month),
                style: AppText.small.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? colors.ink : colors.soft,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
