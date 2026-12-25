import 'package:material_ui/material_ui.dart';

import '../../data/app_database.dart';
import '../../parsing/categorise.dart';
import '../../parsing/parsed_transaction.dart';
import '../../sms/sms_reader.dart';
import 'cash_entry_screen.dart';
import 'transaction_detail_screen.dart';
import 'transaction_format.dart';
import 'transaction_list_controller.dart';

/// A scrolling list of transactions. Tapping one opens it.
class TransactionRows extends StatelessWidget {
  const TransactionRows({
    super.key,
    required this.transactions,
    required this.reader,
    required this.database,
    required this.controller,
    this.selectedIds,
    this.onToggle,
  });

  final List<SavedTransaction> transactions;
  final SmsReader reader;
  final AppDatabase database;
  final TransactionListController controller;

  /// Null when not selecting.
  final Set<int>? selectedIds;

  /// Called for a long press, and for a tap while selecting. Null when nothing can be selected.
  final void Function(SavedTransaction)? onToggle;

  void _open(BuildContext context, SavedTransaction transaction) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => transaction.isCashEntry
          ? CashEntryScreen(database: database, controller: controller, entry: transaction)
          : TransactionDetailScreen(
              transaction: transaction,
              reader: reader,
              database: database,
              controller: controller,
            ),
    ),
  );

  @override
  Widget build(BuildContext context) => ListView.separated(
    physics: const AlwaysScrollableScrollPhysics(),
    // Leaves room to scroll the last row above the add button.
    padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 88),
    itemCount: transactions.length,
    separatorBuilder: (_, _) => const Divider(height: 1),
    itemBuilder: (context, index) => _TransactionRow(
      transactions[index],
      category: controller.categoryOf(transactions[index]),
      isSuggested: controller.isSuggested(transactions[index]),
      isSelected: selectedIds?.contains(transactions[index].id),
      onTap: () => selectedIds == null
          ? _open(context, transactions[index])
          : onToggle!(transactions[index]),
      onLongPress: onToggle == null ? null : () => onToggle!(transactions[index]),
    ),
  );
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow(
    this.transaction, {
    required this.category,
    required this.isSuggested,
    required this.isSelected,
    required this.onTap,
    required this.onLongPress,
  });

  final SavedTransaction transaction;
  final Category? category;
  final bool isSuggested;

  /// Null when not selecting.
  final bool? isSelected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final category = this.category;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    // Failed payments and own transfers aren't spending, so they stand back.
    final isMuted = transaction.isFailed || transaction.isTransfer;
    final details = [
      formatDate(transaction.occurredAt),
      transaction.kindLabel,
      if (transaction.account != null) '•• ${transaction.account}',
    ].join(' · ');
    return ListTile(
      onTap: onTap,
      onLongPress: onLongPress,
      selected: isSelected ?? false,
      leading: isSelected == null ? null : Checkbox(value: isSelected, onChanged: (_) => onTap()),
      title: Text(transaction.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(details),
          if (category != null)
            Text(isSuggested ? '${category.label} · Suggested' : category.label)
          else if (transaction.needsCategory)
            Text('Choose category', style: TextStyle(color: colors.primary)),
          if (transaction.needsReview) Text('Needs review', style: TextStyle(color: colors.error)),
        ],
      ),
      trailing: Text(
        transaction.signedAmount,
        style: theme.textTheme.titleMedium?.copyWith(
          color: isMuted
              ? colors.onSurfaceVariant
              : (transaction.direction == Direction.credit ? colors.primary : colors.onSurface),
          decoration: transaction.isFailed ? TextDecoration.lineThrough : null,
        ),
      ),
    );
  }
}
