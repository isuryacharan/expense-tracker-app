import 'package:material_ui/material_ui.dart';

import '../../data/app_database.dart';
import '../../parsing/categorise.dart';
import '../../parsing/parsed_transaction.dart';
import '../../sms/sms_reader.dart';
import '../notice.dart';
import 'cash_entry_screen.dart';
import 'to_sort_screen.dart';
import 'transaction_detail_screen.dart';
import 'transaction_format.dart';
import 'transaction_list_controller.dart';

class TransactionListScreen extends StatefulWidget {
  const TransactionListScreen({super.key, required this.reader, required this.database});

  final SmsReader reader;
  final AppDatabase database;

  @override
  State<TransactionListScreen> createState() => _TransactionListScreenState();
}

class _TransactionListScreenState extends State<TransactionListScreen> {
  late final TransactionListController _controller;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _controller = TransactionListController(widget.reader, widget.database);
    _lifecycle = AppLifecycleListener(onResume: _controller.refresh);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _open(SavedTransaction transaction) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => transaction.isCashEntry
          ? CashEntryScreen(database: widget.database, controller: _controller, entry: transaction)
          : TransactionDetailScreen(
              transaction: transaction,
              reader: widget.reader,
              database: widget.database,
              controller: _controller,
            ),
    ),
  );

  void _openToSort() => Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => ToSortScreen(controller: _controller)),
  );

  void _addCash() => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => CashEntryScreen(database: widget.database, controller: _controller),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transactions'),
        actions: [
          ListenableBuilder(
            listenable: _controller,
            builder: (context, _) => _controller.toSort.isEmpty
                ? const SizedBox.shrink()
                : TextButton(
                    onPressed: _openToSort,
                    child: Text('To sort (${_controller.toSort.length})'),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addCash,
        tooltip: 'Add cash entry',
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(listenable: _controller, builder: (context, _) => _buildBody()),
    );
  }

  Widget _buildBody() {
    final transactions = _controller.transactions ?? const [];
    if (transactions.isEmpty) {
      if (_controller.importFailed) {
        return Notice(
          title: 'Couldn’t read your messages',
          text: 'Check that SMS access is still allowed, then try again.',
          actions: [FilledButton(onPressed: _controller.refresh, child: const Text('Try again'))],
        );
      }
      if (_controller.isFirstImport || _controller.transactions == null) {
        return const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [CircularProgressIndicator(), Text('Reading your messages…')],
          ),
        );
      }
    }
    return Column(
      children: [
        if (_controller.importFailed) _ImportFailedBanner(onRetry: _controller.refresh),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _controller.refresh,
            child: transactions.isEmpty ? const _EmptyList() : _buildList(transactions),
          ),
        ),
      ],
    );
  }

  Widget _buildList(List<SavedTransaction> transactions) => ListView.separated(
    physics: const AlwaysScrollableScrollPhysics(),
    // Leaves room to scroll the last row above the add button.
    padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 88),
    itemCount: transactions.length,
    separatorBuilder: (_, _) => const Divider(height: 1),
    itemBuilder: (context, index) => _TransactionRow(
      transactions[index],
      category: _controller.categoryOf(transactions[index]),
      onTap: () => _open(transactions[index]),
    ),
  );
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow(this.transaction, {required this.category, required this.onTap});

  final SavedTransaction transaction;
  final Category? category;
  final VoidCallback onTap;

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
      title: Text(transaction.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(details),
          if (category != null)
            Text(category.label)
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

class _ImportFailedBanner extends StatelessWidget {
  const _ImportFailedBanner({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => ListTile(
    tileColor: Theme.of(context).colorScheme.errorContainer,
    title: const Text('Couldn’t check for new messages'),
    trailing: TextButton(onPressed: onRetry, child: const Text('Try again')),
  );
}

/// Fills the screen but still scrolls, so pull to refresh works.
class _EmptyList extends StatelessWidget {
  const _EmptyList();

  @override
  Widget build(BuildContext context) => const CustomScrollView(
    physics: AlwaysScrollableScrollPhysics(),
    slivers: [
      SliverFillRemaining(
        hasScrollBody: false,
        child: Notice(
          title: 'No transactions yet',
          text:
              'Payments from your bank, card, wallet, UPI and FASTag messages will appear here. '
              'Pull down to check again.',
        ),
      ),
    ],
  );
}
