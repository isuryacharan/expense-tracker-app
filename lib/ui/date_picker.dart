import 'package:material_ui/material_ui.dart';

import '../features/transactions/transaction_format.dart';
import 'app_colors.dart';
import 'app_icons.dart';
import 'app_sheet.dart';
import 'app_theme.dart';
import 'glass.dart';

/// Asks for a day up to [today]. Tapping a day chooses it.
Future<DateTime?> pickDate(
  BuildContext context, {
  required DateTime selected,
  required DateTime today,
}) => showAppSheet<DateTime>(
  context,
  title: 'Choose a date',
  children: (_) => [_Calendar(selected: selected, today: today)],
);

class _Calendar extends StatefulWidget {
  const _Calendar({required this.selected, required this.today});

  final DateTime selected;
  final DateTime today;

  @override
  State<_Calendar> createState() => _CalendarState();
}

class _CalendarState extends State<_Calendar> {
  late DateTime _month = DateTime(widget.selected.year, widget.selected.month);

  void _move(int months) => setState(() => _month = DateTime(_month.year, _month.month + months));

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final today = widget.today;
    final days = DateUtils.getDaysInMonth(_month.year, _month.month);
    // Weeks start on Monday.
    final blanks = _month.weekday - 1;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Column(
        children: [
          Row(
            children: [
              RoundButton(
                icon: AppIcons.caretLeftBold,
                tooltip: 'Previous month',
                isFlat: true,
                onPressed: _month.year > 2000 ? () => _move(-1) : null,
              ),
              Expanded(
                child: Text(
                  monthTitle(_month, today),
                  textAlign: TextAlign.center,
                  style: AppText.row,
                ),
              ),
              RoundButton(
                icon: AppIcons.caretRightBold,
                tooltip: 'Next month',
                isFlat: true,
                onPressed: _month.isBefore(DateTime(today.year, today.month))
                    ? () => _move(1)
                    : null,
              ),
            ],
          ),
          Row(
            children: [
              for (final day in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                Expanded(
                  child: Text(
                    day,
                    textAlign: TextAlign.center,
                    style: AppText.small.copyWith(color: colors.soft),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          // Always six weeks, so the arrows stay in place.
          for (var week = 0; week < 6; week++)
            Row(
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(child: _day(context, week * 7 + i - blanks + 1, days)),
              ],
            ),
        ],
      ),
    );
  }

  Widget _day(BuildContext context, int day, int days) {
    if (day < 1 || day > days) return const SizedBox(height: 46);
    final colors = AppColors.of(context);
    final date = DateTime(_month.year, _month.month, day);
    final isSelected = DateUtils.isSameDay(date, widget.selected);
    final isToday = DateUtils.isSameDay(date, widget.today);
    final isFuture = date.isAfter(widget.today);
    return Semantics(
      label: formatDate(date),
      child: Pressable(
        onTap: isFuture ? null : () => Navigator.pop(context, date),
        selected: isSelected,
        scale: 0.85,
        child: Container(
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isSelected ? colors.ink : null,
            border: isToday ? Border.all(color: colors.ink, width: 1.5) : null,
          ),
          child: Text(
            '$day',
            style: AppText.amount.copyWith(
              color: isSelected ? colors.base : colors.ink.withValues(alpha: isFuture ? 0.3 : 1),
            ),
          ),
        ),
      ),
    );
  }
}
