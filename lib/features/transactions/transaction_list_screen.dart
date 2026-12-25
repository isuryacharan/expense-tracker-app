import 'package:material_ui/material_ui.dart';

import '../../data/app_database.dart';
import '../../sms/sms_reader.dart';
import '../accounts/account_filter_bar.dart';
import 'cash_entry_screen.dart';
import 'to_sort_screen.dart';
import 'transaction_list_controller.dart';
import 'transaction_rows.dart';
import 'transactions_body.dart';

class TransactionListScreen extends StatelessWidget {
  const TransactionListScreen({
    super.key,
    required this.reader,
    required this.database,
    required this.controller,
  });

  final SmsReader reader;
  final AppDatabase database;
  final TransactionListController controller;

  void _push(BuildContext context, Widget screen) =>
      Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Transactions'),
      actions: [
        ListenableBuilder(
          listenable: controller,
          builder: (context, _) => controller.toSort.isEmpty
              ? const SizedBox.shrink()
              : TextButton(
                  onPressed: () => _push(context, ToSortScreen(controller: controller)),
                  child: Text('To sort (${controller.toSort.length})'),
                ),
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton(
      onPressed: () => _push(context, CashEntryScreen(database: database, controller: controller)),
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
              reader: reader,
              database: database,
              controller: controller,
            ),
          ),
        ],
      ),
    ),
  );
}
