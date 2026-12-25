import 'package:material_ui/material_ui.dart';

import '../transactions/transaction_list_controller.dart';

/// Chooses the account that Overview and Transactions show. Hidden while there is only one choice.
class AccountFilterBar extends StatelessWidget {
  const AccountFilterBar({super.key, required this.controller, this.padding = EdgeInsets.zero});

  final TransactionListController controller;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final options = controller.accountFilters;
    if (options.length < 2) return const SizedBox.shrink();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        spacing: 8,
        children: [
          for (final (key, label) in [(null, 'All accounts'), ...options])
            ChoiceChip(
              label: Text(label),
              selected: controller.accountFilter == key,
              onSelected: (_) => controller.filterByAccount(key),
            ),
        ],
      ),
    );
  }
}
