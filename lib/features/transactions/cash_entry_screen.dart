import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/app_database.dart';
import '../../parsing/categorise.dart';
import '../../parsing/parse_transaction.dart';
import '../../parsing/parsed_transaction.dart';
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
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isAfter(now) ? now : _date,
      firstDate: DateTime(2000),
      lastDate: now,
    );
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
      return ListTile(
        contentPadding: EdgeInsets.zero,
        onTap: () => _pickCategory(category),
        leading: Icon(category?.icon ?? Icons.label_outline),
        title: const Text('Category'),
        trailing: Text(category?.label ?? 'Choose (optional)'),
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
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this cash entry?'),
        content: const Text('This can’t be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await _finish(() => widget.database.deleteCashEntry(widget.entry!.id));
    }
  }

  /// Runs [change] once, then closes the screen. Keeps what was typed if it fails.
  Future<void> _finish(Future<void> Function() change) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await change();
    } on Exception {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Couldn’t save the change. Try again.')));
      return;
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.entry == null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isNew ? 'Add cash' : 'Edit cash'),
        actions: [
          if (!isNew)
            IconButton(
              onPressed: _busy ? null : _delete,
              tooltip: 'Delete',
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<Direction>(
              segments: const [
                ButtonSegment(value: Direction.debit, label: Text('Spent')),
                ButtonSegment(value: Direction.credit, label: Text('Received')),
              ],
              selected: {_direction},
              onSelectionChanged: (selected) => setState(() => _direction = selected.single),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amount,
              autofocus: isNew,
              decoration: const InputDecoration(
                labelText: 'Amount',
                prefixText: '₹ ',
                border: OutlineInputBorder(),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.,]'))],
              textInputAction: TextInputAction.next,
              validator: (value) => parseTypedAmount(value ?? '') == null
                  ? 'Enter an amount, such as 50 or 49.50'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _description,
              decoration: const InputDecoration(
                labelText: 'What was it for? (optional)',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              maxLength: 60,
              onFieldSubmitted: (_) => _save(),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              onTap: _pickDate,
              leading: const Icon(Icons.calendar_today_outlined),
              title: const Text('Date'),
              trailing: Text(formatDate(_date)),
            ),
            if (_direction == Direction.debit) _buildCategory(),
            const SizedBox(height: 16),
            FilledButton(onPressed: _busy ? null : _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
