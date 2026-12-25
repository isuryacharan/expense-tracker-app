import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/app_database.dart';
import '../../parsing/categorise.dart';
import '../../parsing/parse_transaction.dart';
import '../../parsing/parsed_transaction.dart';
import '../../ui/app_colors.dart';
import '../../ui/app_icons.dart';
import '../../ui/app_page.dart';
import '../../ui/app_sheet.dart';
import '../../ui/app_theme.dart';
import '../../ui/date_picker.dart';
import '../../ui/glass.dart';
import '../../ui/switches.dart';
import 'category_picker.dart';
import 'transaction_format.dart';
import 'transaction_list_controller.dart';

/// Adds a cash entry, or edits [entry].
class CashEntryScreen extends StatefulWidget {
  const CashEntryScreen({super.key, required this.database, required this.controller, this.entry});

  final AppDatabase database;
  final TransactionListController controller;
  final SavedTransaction? entry;

  @override
  State<CashEntryScreen> createState() => _CashEntryScreenState();
}

class _CashEntryScreenState extends State<CashEntryScreen> {
  final _form = GlobalKey<FormState>();
  late final _amount = TextEditingController(text: _initialAmount());
  late final _description = TextEditingController(text: widget.entry?.merchant);
  late Direction _direction = widget.entry?.direction ?? Direction.debit;
  late DateTime _date = widget.entry?.occurredAt ?? DateTime.now();

  /// Null leaves the choice to the description.
  late Category? _category = widget.entry?.ownCategory;
  bool _busy = false;
  bool _failed = false;

  String _initialAmount() {
    final minor = widget.entry?.amountMinor;
    if (minor == null) return '';
    final fraction = minor % 100;
    return fraction == 0
        ? '${minor ~/ 100}'
        : '${minor ~/ 100}.${fraction.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _amount.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    FocusScope.of(context).unfocus();
    final picked = await pickDate(context, selected: _date, today: now);
    if (picked == null || !mounted || DateUtils.isSameDay(picked, _date)) return;
    // Today keeps the time, so new entries stay in order.
    setState(() => _date = DateUtils.isSameDay(picked, now) ? now : picked);
  }

  Future<void> _pickCategory(Category? current) async {
    final choice = await pickCategory(context, title: 'Category', selected: current);
    if (choice != null && mounted) setState(() => _category = choice.category);
  }

  Widget _buildCategory() => ListenableBuilder(
    listenable: _description,
    builder: (context, _) {
      final category = _category ?? widget.controller.suggestCategory(_description.text);
      return AppRow(
        onTap: () => _pickCategory(category),
        leading: IconOrb(category.icon, color: category.color),
        title: 'Category',
        trailing: _Choice(category?.label ?? 'Choose (optional)'),
      );
    },
  );

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final description = _description.text.trim();
    await _finish(
      () => widget.database.saveCashEntry(
        id: widget.entry?.id,
        amountMinor: parseTypedAmount(_amount.text)!,
        direction: _direction,
        description: description.isEmpty ? null : description,
        occurredAt: _date,
        category: _direction == Direction.debit ? _category : null,
      ),
    );
  }

  Future<void> _delete() async {
    final confirmed = await confirm(
      context,
      title: 'Delete this cash entry?',
      text: 'This can’t be undone.',
      action: 'Delete',
    );
    if (confirmed && mounted) {
      await _finish(() => widget.database.deleteCashEntry(widget.entry!.id));
    }
  }

  /// Runs [change] once, then closes the screen. Keeps what was typed if it fails.
  Future<void> _finish(Future<void> Function() change) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      await change();
    } on Exception {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _failed = true;
      });
      return;
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.entry == null;
    final colors = AppColors.of(context);
    final safe = MediaQuery.paddingOf(context);
    final amountStyle = AppText.bigAmount.copyWith(color: colors.ink);
    return AppPage(
      ground: Ground.sorting,
      bar: PageBar(
        actions: [
          if (!isNew)
            RoundButton(
              icon: AppIcons.trashBold,
              tooltip: 'Delete',
              onPressed: _busy ? null : _delete,
            ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: EdgeInsets.fromLTRB(16, safe.top + pageTopUnderBar, 16, safe.bottom + 24),
          children: [
            PageTitle(isNew ? 'Add cash' : 'Edit cash'),
            const SizedBox(height: 14),
            SlidingChoice(
              labels: const ['Spent', 'Received'],
              selected: _direction == Direction.debit ? 0 : 1,
              onSelected: (index) =>
                  setState(() => _direction = index == 0 ? Direction.debit : Direction.credit),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _amount,
              autofocus: isNew,
              textAlign: TextAlign.center,
              style: amountStyle,
              decoration: InputDecoration(
                labelText: 'Amount',
                floatingLabelAlignment: FloatingLabelAlignment.center,
                prefixText: '₹',
                prefixStyle: amountStyle.copyWith(
                  color: colors.ink.withValues(alpha: 0.5),
                  fontWeight: FontWeight.w500,
                ),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.,]'))],
              textInputAction: TextInputAction.next,
              validator: (value) => parseTypedAmount(value ?? '') == null
                  ? 'Enter an amount, such as 50 or 49.50'
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _description,
              style: AppText.row.copyWith(color: colors.ink),
              decoration: const InputDecoration(
                labelText: 'What was it for? (optional)',
                counterText: '',
              ),
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              maxLength: 60,
              onFieldSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 14),
            Panel(
              children: [
                AppRow(
                  onTap: _pickDate,
                  leading: const IconOrb(AppIcons.calendarBlankBold),
                  title: 'Date',
                  trailing: _Choice(formatDay(_date, DateTime.now())),
                ),
                if (_direction == Direction.debit) _buildCategory(),
              ],
            ),
            const SizedBox(height: 20),
            if (_failed)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  'Couldn’t save the change. Try again.',
                  textAlign: TextAlign.center,
                  style: AppText.body.copyWith(color: colors.danger),
                ),
              ),
            PillButton('Save', isWide: true, isFilled: true, onPressed: _busy ? null : _save),
          ],
        ),
      ),
    );
  }
}

/// The current value of a row, with an arrow.
class _Choice extends StatelessWidget {
  const _Choice(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 6,
    children: [
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 180),
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.body.copyWith(color: AppColors.of(context).soft),
        ),
      ),
      const RowArrow(),
    ],
  );
}
