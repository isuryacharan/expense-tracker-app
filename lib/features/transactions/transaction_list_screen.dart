import 'package:material_ui/material_ui.dart';

import '../../data/app_database.dart';
import '../../sms/sms_reader.dart';
import '../accounts/account_filter_bar.dart';
import 'cash_entry_screen.dart';
import 'to_sort_screen.dart';
import 'merge_selection.dart';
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

  void _push(Widget screen) =>
      Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) => buildSelectionScope(
    child: Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: ListenableBuilder(listenable: controller, builder: (context, _) => _buildAppBar()),
      ),
      floatingActionButton: selectedIds != null
          ? null
          : FloatingActionButton(
              onPressed: () => _push(CashEntryScreen(database: database, controller: controller)),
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
                database: database,
                controller: controller,
                selectedIds: selectedIds,
                onToggle: toggleSelected,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _buildAppBar() {
    if (selectedIds == null) {
      return AppBar(
        title: const Text('Transactions'),
        actions: [
          if (controller.toSort.isNotEmpty)
            TextButton(
              onPressed: () => _push(ToSortScreen(controller: controller)),
              child: Text('To sort (${controller.toSort.length})'),
            ),
          if ((controller.transactions?.length ?? 0) > 1) buildSelectButton(),
        ],
      );
    }
    return buildSelectionAppBar();
  }
}
