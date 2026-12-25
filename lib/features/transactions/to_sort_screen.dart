import 'package:material_ui/material_ui.dart';

import 'category_picker.dart';
import 'transaction_format.dart';
import 'transaction_list_controller.dart';

/// Payments that the owner hasn't sorted, grouped by merchant so that one choice can sort many.
/// Suggestions only need confirming.
class ToSortScreen extends StatelessWidget {
  const ToSortScreen({super.key, required this.controller});

  final TransactionListController controller;

  Future<void> _choose(BuildContext context, UnsortedGroup group) async {
    final choice = await pickCategory(
      context,
      title: group.title,
      selected: group.suggested,
      guesses: group.suggestion?.guesses ?? const [],
    );
    if (choice != null) await controller.sortGroup(group, choice.category);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('To sort')),
    body: ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final groups = controller.toSort;
        if (groups.isEmpty) return const Center(child: Text('Everything is sorted.'));
        return ListView.separated(
          padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 16),
          itemCount: groups.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final group = groups[index];
            final latest = group.transactions.first;
            final count = group.transactions.length;
            final suggested = group.suggested;
            final details = count == 1
                ? '${formatMoney(latest.amountMinor, latest.currency)} · '
                      '${formatDate(latest.occurredAt)}'
                : '$count payments · latest ${formatDate(latest.occurredAt)}';
            return ListTile(
              onTap: () => _choose(context, group),
              title: Text(group.title, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(
                suggested == null ? details : '$details\nSuggested: ${suggested.label}',
              ),
              trailing: suggested == null
                  ? const Icon(Icons.chevron_right)
                  : IconButton(
                      onPressed: () => controller.sortGroup(group, suggested),
                      tooltip: 'Confirm ${suggested.label}',
                      icon: const Icon(Icons.check),
                    ),
            );
          },
        );
      },
    ),
  );
}
