import 'package:material_ui/material_ui.dart';

import '../../data/app_database.dart';
import 'transaction_format.dart';
import 'transaction_list_controller.dart';

/// Lets a screen with TransactionRows select several transactions and merge them, when they are
/// about one payment.
mixin MergeSelection<T extends StatefulWidget> on State<T> {
  AppDatabase get database;
  TransactionListController get controller;

  /// Null when not selecting.
  Set<int>? selectedIds;

  /// Leaves out transactions that disappeared since they were selected.
  List<SavedTransaction> get _selected => [
    for (final t in controller.transactions ?? const <SavedTransaction>[])
      if (selectedIds?.contains(t.id) ?? false) t,
  ];

  void toggleSelected(SavedTransaction transaction) => setState(() {
    final ids = selectedIds ??= {};
    if (!ids.remove(transaction.id)) ids.add(transaction.id);
  });

  void stopSelecting() => setState(() => selectedIds = null);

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
    await database.mergeTransactions([
      for (final t in selected)
        if (t.id != kept.id) t.id,
    ], into: kept.id);
    if (mounted) stopSelecting();
  }

  /// Makes Back end the selection instead of leaving the screen.
  Widget buildSelectionScope({required Widget child}) => PopScope(
    canPop: selectedIds == null,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) stopSelecting();
    },
    child: child,
  );

  Widget buildSelectButton() => IconButton(
    onPressed: () => setState(() => selectedIds = {}),
    tooltip: 'Select to merge',
    icon: const Icon(Icons.checklist),
  );

  /// Replaces the screen's own app bar while selecting.
  AppBar buildSelectionAppBar() {
    final selected = _selected;
    final canMerge = selected.length > 1 && selected.any((t) => !t.isCashEntry);
    return AppBar(
      leading: IconButton(
        onPressed: stopSelecting,
        tooltip: 'Stop selecting',
        icon: const Icon(Icons.close),
      ),
      title: Text(selected.isEmpty ? 'Select duplicates' : '${selected.length} selected'),
      actions: [TextButton(onPressed: canMerge ? _merge : null, child: const Text('Merge'))],
    );
  }
}
