import 'package:material_ui/material_ui.dart';

import '../../data/app_database.dart';
import '../../sms/sms_reader.dart';
import '../../ui/app_colors.dart';
import '../../ui/app_icons.dart';
import '../../ui/app_page.dart';
import '../../ui/app_theme.dart';
import '../../ui/glass.dart';
import '../accounts/account_filter_bar.dart';
import 'cash_entry_screen.dart';
import 'merge_selection.dart';
import 'recent_messages_screen.dart';
import 'to_sort_screen.dart';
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

class _TransactionListScreenState extends State<TransactionListScreen> with MergeSelection {
  @override
  AppDatabase get database => widget.database;
  @override
  TransactionListController get controller => widget.controller;

  void _push(Widget screen) => Navigator.push<void>(context, AppRoute(screen));

  @override
  Widget build(BuildContext context) => buildSelectionScope(
    child: Stack(
      children: [
        Positioned.fill(
          child: TransactionsBody(
            controller: controller,
            builder: (context, _) => TransactionRows(
              transactions: controller.filteredTransactions,
              reader: widget.reader,
              database: database,
              controller: controller,
              selectedIds: selectedIds,
              onToggle: toggleSelected,
              header: [
                const PageTitle('Activity'),
                if (controller.toSort.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: _ToSortBanner(
                      count: controller.toSort.length,
                      onTap: () => _push(ToSortScreen(controller: controller)),
                    ),
                  ),
                AccountFilterBar(controller: controller, padding: const EdgeInsets.only(top: 14)),
              ],
            ),
          ),
        ),
        Positioned(
          top: MediaQuery.paddingOf(context).top + pageTop,
          left: 16,
          right: 16,
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, _) => selectedIds != null
                ? buildSelectionBar()
                : PageBar(
                    showBack: false,
                    actions: [
                      RoundButton(
                        icon: AppIcons.question,
                        tooltip: 'Missing a payment?',
                        onPressed: () => _push(
                          RecentMessagesScreen(
                            reader: widget.reader,
                            database: database,
                            controller: controller,
                          ),
                        ),
                      ),
                      if ((controller.transactions?.length ?? 0) > 1) buildSelectButton(),
                      RoundButton(
                        icon: AppIcons.plusBold,
                        tooltip: 'Add cash entry',
                        isFilled: true,
                        onPressed: () =>
                            _push(CashEntryScreen(database: database, controller: controller)),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    ),
  );
}

class _ToSortBanner extends StatelessWidget {
  const _ToSortBanner({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Glass(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      child: AppRow(
        onTap: onTap,
        leading: Container(
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(color: colors.ink, borderRadius: BorderRadius.circular(22)),
          child: Text(
            '$count',
            style: AppText.amount.copyWith(
              color: colors.base,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        title: 'To sort',
        subtitle: count == 1 ? 'One place needs a category' : '$count places need a category',
        trailing: const RowArrow(),
      ),
    );
  }
}
