import 'package:material_ui/material_ui.dart';

import '../../data/app_database.dart';
import '../../parsing/categorise.dart';
import '../../sms/sms_reader.dart';
import '../transactions/merge_selection.dart';
import '../transactions/transaction_format.dart';
import '../transactions/transaction_list_controller.dart';
import '../transactions/transaction_rows.dart';
import 'spending_summary.dart';

/// The payments and refunds behind one category's total for a month, in the chosen account.
class CategoryTransactionsScreen extends StatefulWidget {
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
  State<CategoryTransactionsScreen> createState() => _CategoryTransactionsScreenState();
}

class _CategoryTransactionsScreenState extends State<CategoryTransactionsScreen>
    with MergeSelection {
  @override
  AppDatabase get database => widget.database;
  @override
  TransactionListController get controller => widget.controller;
  DateTime get month => widget.month;
  Category? get category => widget.category;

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
      return buildSelectionScope(
        child: Scaffold(
          appBar: selectedIds != null
              ? buildSelectionAppBar()
              : AppBar(
                  title: Text(category?.label ?? 'Not sorted'),
                  actions: [if (transactions.length > 1) buildSelectButton()],
                ),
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
      );
    },
  );
}
