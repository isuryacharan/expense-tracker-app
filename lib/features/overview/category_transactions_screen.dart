import 'package:material_ui/material_ui.dart';

import '../../data/app_database.dart';
import '../../parsing/categorise.dart';
import '../../sms/sms_reader.dart';
import '../transactions/transaction_format.dart';
import '../transactions/transaction_list_controller.dart';
import '../transactions/transaction_rows.dart';
import 'spending_summary.dart';

/// The payments and refunds behind one category's total for a month, in the chosen account.
class CategoryTransactionsScreen extends StatelessWidget {
  const CategoryTransactionsScreen({
    super.key,
    required this.month,
    required this.category,
    required this.reader,
    required this.database,
    required this.controller,
  });

  final DateTime month;

  /// Null for payments that aren't sorted yet.
  final Category? category;
  final SmsReader reader;
  final AppDatabase database;
  final TransactionListController controller;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final summary = summariseMonths(
        controller.filteredTransactions,
        controller.categoryOf,
      )[month];
      final transactions = summary?.transactions[category] ?? const [];
      final total = formatTotal(summary?.byCategory[category] ?? 0);
      return Scaffold(
        appBar: AppBar(title: Text(category?.label ?? 'Not sorted')),
        body: Column(
          children: [
            ListTile(
              title: Text('${shortMonth(month)} ${month.year}'),
              trailing: Text(total, style: Theme.of(context).textTheme.titleMedium),
            ),
            const Divider(height: 1),
            Expanded(
              child: transactions.isEmpty
                  ? const Center(child: Text('Nothing here any more.'))
                  : TransactionRows(
                      transactions: transactions,
                      reader: reader,
                      database: database,
                      controller: controller,
                    ),
            ),
          ],
        ),
      );
    },
  );
}
