import 'package:material_ui/material_ui.dart';

import '../../data/app_database.dart';
import '../../ui/app_icons.dart';
import '../../ui/app_page.dart';
import '../../ui/app_sheet.dart';
import '../../ui/app_theme.dart';
import '../../ui/glass.dart';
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
    final kept = await showAppSheet<SavedTransaction>(
      context,
      title: 'Merge ${selected.length} transactions',
      text:
          'For messages about the same payment. Which one do you want to keep? The others are '
          'hidden and not counted. You can separate them again from its details.',
      children: (context) => [
        for (final t in selected)
          // The details screen, which can separate them again, is only for messages.
          if (!t.isCashEntry)
            AppRow(
              title: t.title,
              subtitle: '${t.kindLabel} · ${t.sender}\n${formatDateTime(t.receivedAt)}',
              trailing: Text(t.signedAmount, style: AppText.amount),
              onTap: () => Navigator.pop(context, t),
            ),
      ],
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

  Widget buildSelectButton() => RoundButton(
    icon: AppIcons.listChecksBold,
    tooltip: 'Select to merge',
    onPressed: () => setState(() => selectedIds = {}),
  );

  /// Replaces the screen's own bar while selecting.
  Widget buildSelectionBar() {
    final selected = _selected;
    final canMerge = selected.length > 1 && selected.any((t) => !t.isCashEntry);
    return SelectionBar(
      title: selected.isEmpty ? 'Select duplicates' : '${selected.length} selected',
      onStop: stopSelecting,
      onMerge: canMerge ? _merge : null,
    );
  }
}
