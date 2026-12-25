import 'package:material_ui/material_ui.dart';

import '../../ui/app_icons.dart';
import '../../ui/app_sheet.dart';
import '../../ui/app_theme.dart';
import '../../ui/glass.dart';
import '../transactions/transaction_list_controller.dart';

/// Chooses the account that Overview and Activity show. Hidden while there is only one choice.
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
      clipBehavior: Clip.none,
      padding: padding,
      child: Row(
        spacing: 7,
        children: [
          for (final (key, label) in [(null, 'All accounts'), ...options])
            GlassChip(
              label,
              selected: controller.accountFilter == key,
              onTap: () => controller.filterByAccount(key),
            ),
        ],
      ),
    );
  }
}

/// The same choice behind one button, for Overview.
class AccountFilterButton extends StatelessWidget {
  const AccountFilterButton({super.key, required this.controller});

  final TransactionListController controller;

  Future<void> _choose(BuildContext context) async {
    final choice = await showAppSheet<(String?,)>(
      context,
      title: 'Show spending from',
      children: (context) => [
        for (final (key, label) in [(null, 'All accounts'), ...controller.accountFilters])
          AppRow(
            leading: IconOrb(key == null ? AppIcons.chartDonut : AppIcons.wallet),
            title: label,
            selected: controller.accountFilter == key,
            trailing: controller.accountFilter == key
                ? const Icon(AppIcons.checkBold, size: 18)
                : null,
            onTap: () => Navigator.pop(context, (key,)),
          ),
      ],
    );
    if (choice != null) controller.filterByAccount(choice.$1);
  }

  @override
  Widget build(BuildContext context) {
    if (controller.accountFilters.length < 2) return const SizedBox.shrink();
    final label = controller.accountFilterLabel;
    if (label == null) {
      return RoundButton(
        icon: AppIcons.slidersHorizontalBold,
        tooltip: 'Choose account',
        onPressed: () => _choose(context),
      );
    }
    return Tooltip(
      message: 'Choose account',
      child: Pressable(
        onTap: () => _choose(context),
        child: Glass(
          radius: 24,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Text(label, style: AppText.row, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ),
    );
  }
}
