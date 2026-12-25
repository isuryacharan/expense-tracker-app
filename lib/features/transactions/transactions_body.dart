import 'package:material_ui/material_ui.dart';

import '../../data/app_database.dart';
import '../notice.dart';
import 'transaction_list_controller.dart';

/// Handles loading, errors and an empty list, then shows [builder]. It must return a scrolling
/// widget, so that pull to refresh works.
class TransactionsBody extends StatelessWidget {
  const TransactionsBody({super.key, required this.controller, required this.builder});

  final TransactionListController controller;
  final Widget Function(BuildContext context, List<SavedTransaction> transactions) builder;

  @override
  Widget build(BuildContext context) =>
      ListenableBuilder(listenable: controller, builder: (context, _) => _build(context));

  Widget _build(BuildContext context) {
    final transactions = controller.transactions ?? const [];
    if (transactions.isEmpty) {
      if (controller.importFailed) {
        return Notice(
          title: 'Couldn’t read your messages',
          text: 'Check that SMS access is still allowed, then try again.',
          actions: [FilledButton(onPressed: controller.refresh, child: const Text('Try again'))],
        );
      }
      if (controller.isFirstImport || controller.transactions == null) {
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
        if (controller.importFailed) _ImportFailedBanner(onRetry: controller.refresh),
        Expanded(
          child: RefreshIndicator(
            onRefresh: controller.refresh,
            child: transactions.isEmpty ? const _EmptyList() : builder(context, transactions),
          ),
        ),
      ],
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
