import 'package:material_ui/material_ui.dart';

import 'category_picker.dart';
import 'transaction_format.dart';
import 'transaction_list_controller.dart';

/// Payments without a category, grouped by merchant so that one choice can sort many.
class ToSortScreen extends StatelessWidget {
  const ToSortScreen({super.key, required this.controller});

  final TransactionListController controller;

  Future<void> _choose(BuildContext context, UnsortedGroup group) async {
    final choice = await pickCategory(context, title: group.title);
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
            return ListTile(
              onTap: () => _choose(context, group),
              title: Text(group.title, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(
                count == 1
                    ? '${formatMoney(latest.amountMinor, latest.currency)} · '
                          '${formatDate(latest.occurredAt)}'
                    : '$count payments · latest ${formatDate(latest.occurredAt)}',
              ),
              trailing: const Icon(Icons.chevron_right),
            );
          },
        );
      },
    ),
  );
}
