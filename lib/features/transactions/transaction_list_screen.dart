import 'package:material_ui/material_ui.dart';

import '../../data/app_database.dart';
import '../../sms/sms_reader.dart';
import '../accounts/account_filter_bar.dart';
import 'cash_entry_screen.dart';
import 'to_sort_screen.dart';
import 'transaction_format.dart';
import 'transaction_list_controller.dart';
import 'transaction_rows.dart';
import 'transactions_body.dart';

/// Every transaction. Several can be selected and merged when they are about one payment.
class TransactionListScreen extends StatefulWidget {
  const TransactionListScreen({
    super.key,
    required this.reader,
    required this.database,
    required this.controller,
  });

  final SmsReader reader;
  final AppDatabase database;
  final TransactionListController controller;

  @override
  State<TransactionListScreen> createState() => _TransactionListScreenState();
}

class _TransactionListScreenState extends State<TransactionListScreen> {
  /// Null when not selecting.
  Set<int>? _selectedIds;

  TransactionListController get controller => widget.controller;

  /// Leaves out transactions that disappeared since they were selected.
  List<SavedTransaction> get _selected => [
    for (final t in controller.transactions ?? const <SavedTransaction>[])
      if (_selectedIds?.contains(t.id) ?? false) t,
  ];

  void _toggle(SavedTransaction transaction) => setState(() {
    final ids = _selectedIds ??= {};
    if (!ids.remove(transaction.id)) ids.add(transaction.id);
  });

  void _stopSelecting() => setState(() => _selectedIds = null);

  void _push(Widget screen) =>
      Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));

  Future<void> _merge() async {
    final selected = _selected;
    final kept = await showDialog<SavedTransaction>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text('Merge ${selected.length} transactions'),
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text(
              'For messages about the same payment. Which one do you want to keep? The others are '
              'hidden and not counted. You can separate them again from its details.',
            ),
          ),
          for (final t in selected)
            // The details screen, which can separate them again, is only for messages.
            if (!t.isCashEntry)
              ListTile(
                title: Text(t.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text('${t.kindLabel} · ${t.sender}\n${formatDateTime(t.receivedAt)}'),
                trailing: Text(t.signedAmount),
                onTap: () => Navigator.pop(context, t),
              ),
        ],
      ),
    );
    if (kept == null) return;
    await widget.database.mergeTransactions([
      for (final t in selected)
        if (t.id != kept.id) t.id,
    ], into: kept.id);
    if (mounted) _stopSelecting();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    // Back ends the selection instead of closing the app.
    canPop: _selectedIds == null,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _stopSelecting();
    },
    child: Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: ListenableBuilder(listenable: controller, builder: (context, _) => _buildAppBar()),
      ),
      floatingActionButton: _selectedIds != null
          ? null
          : FloatingActionButton(
              onPressed: () =>
                  _push(CashEntryScreen(database: widget.database, controller: controller)),
              tooltip: 'Add cash entry',
              child: const Icon(Icons.add),
            ),
      body: TransactionsBody(
        controller: controller,
        builder: (context, _) => Column(
          children: [
            AccountFilterBar(
              controller: controller,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            ),
            Expanded(
              child: TransactionRows(
                transactions: controller.filteredTransactions,
                reader: widget.reader,
                database: widget.database,
                controller: controller,
                selectedIds: _selectedIds,
                onToggle: _toggle,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _buildAppBar() {
    if (_selectedIds == null) {
      return AppBar(
        title: const Text('Transactions'),
        actions: [
          if (controller.toSort.isNotEmpty)
            TextButton(
              onPressed: () => _push(ToSortScreen(controller: controller)),
              child: Text('To sort (${controller.toSort.length})'),
            ),
          if ((controller.transactions?.length ?? 0) > 1)
            IconButton(
              onPressed: () => setState(() => _selectedIds = {}),
              tooltip: 'Select to merge',
              icon: const Icon(Icons.checklist),
            ),
        ],
      );
    }
    final selected = _selected;
    final canMerge = selected.length > 1 && selected.any((t) => !t.isCashEntry);
    return AppBar(
      leading: IconButton(
        onPressed: _stopSelecting,
        tooltip: 'Stop selecting',
        icon: const Icon(Icons.close),
      ),
      title: Text(selected.isEmpty ? 'Select duplicates' : '${selected.length} selected'),
      actions: [TextButton(onPressed: canMerge ? _merge : null, child: const Text('Merge'))],
    );
  }
}
