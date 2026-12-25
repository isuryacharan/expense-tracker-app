import 'package:material_ui/material_ui.dart';

import '../transactions/transaction_format.dart';

/// One column per month. The selected month has the accent colour, and tapping another selects it.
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

  static const _columnHeight = 120.0;

  @override
  Widget build(BuildContext context) {
    final largest = totals.values.fold(0, (a, b) => b > a ? b : a);
    return Row(
      children: [
        for (final MapEntry(key: month, value: minor) in totals.entries)
          Expanded(child: _buildColumn(context, month, minor, largest)),
      ],
    );
  }

  Widget _buildColumn(BuildContext context, DateTime month, int minor, int largest) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isSelected = month == selected;
    // Refunds can make a month negative, which has no column.
    final height = largest <= 0 || minor <= 0 ? 0.0 : _columnHeight * minor / largest;
    return Semantics(
      button: true,
      selected: isSelected,
      label: '${shortMonth(month)} ${month.year}, ${formatTotal(minor)}',
      excludeSemantics: true,
      onTap: () => onSelected(month),
      // The whole slot is the target, not only the column.
      child: InkWell(
        onTap: () => onSelected(month),
        child: Column(
          children: [
            Container(
              height: _columnHeight,
              alignment: Alignment.bottomCenter,
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: colors.outlineVariant)),
              ),
              child: Container(
                width: 24,
                height: height,
                decoration: BoxDecoration(
                  color: isSelected ? colors.primary : colors.outline,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                shortMonth(month),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isSelected ? colors.onSurface : colors.onSurfaceVariant,
                  fontWeight: isSelected ? FontWeight.bold : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
