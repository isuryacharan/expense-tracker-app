import 'package:material_ui/material_ui.dart';

import '../../data/app_database.dart';
import '../../parsing/accounts.dart';
import '../../parsing/parsed_transaction.dart';
import '../../sms/sms_reader.dart';
import '../notice.dart';
import '../transactions/transaction_format.dart';
import '../transactions/transaction_list_controller.dart';
import '../transactions/transactions_body.dart';
import 'account_detail_screen.dart';

/// Every account that the messages mention, with its balance.
class AccountsScreen extends StatelessWidget {
  const AccountsScreen({
    super.key,
    required this.reader,
    required this.database,
    required this.controller,
  });

  final SmsReader reader;
  final AppDatabase database;
  final TransactionListController controller;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Accounts')),
    body: TransactionsBody(controller: controller, builder: (context, _) => _buildList(context)),
  );

  Widget _buildList(BuildContext context) {
    final shown = controller.accounts.where((account) => !account.isHidden);
    final hidden = controller.accounts.where((account) => account.isHidden).toList();
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        if (controller.accounts.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 96),
            child: Notice(
              title: 'No accounts yet',
              text: 'An account appears here when a message mentions its number.',
            ),
          ),
        for (final (type, heading) in const [
          (AccountType.savings, 'Savings accounts'),
          (AccountType.creditCard, 'Credit cards'),
          (AccountType.wallet, 'Wallets'),
          (null, 'Type not known'),
        ])
          if (shown.where((account) => account.type == type).toList() case final accounts
              when accounts.isNotEmpty) ...[
            _Heading(heading),
            for (final account in accounts) _row(context, account),
          ],
        if (hidden.isNotEmpty)
          ExpansionTile(
            title: Text('Hidden (${hidden.length})'),
            children: [for (final account in hidden) _row(context, account)],
          ),
      ],
    );
  }

  Widget _row(BuildContext context, Account account) {
    final theme = Theme.of(context);
    final balance = account.balance;
    final owed = account.owedMinor;
    final isCard = account.type == AccountType.creditCard;
    return ListTile(
      leading: Icon(account.type.icon),
      title: Text(account.label, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(describeReport(account)),
          if (owed != null) Text('About ${formatTotal(owed)} owed'),
          if (account.type == null)
            Text('Choose type', style: TextStyle(color: theme.colorScheme.primary)),
        ],
      ),
      trailing: balance == null
          ? null
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(formatTotal(balance.minor), style: theme.textTheme.titleMedium),
                if (isCard) const Text('available'),
              ],
            ),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => AccountDetailScreen(
            accountKey: account.key,
            reader: reader,
            database: database,
            controller: controller,
          ),
        ),
      ),
    );
  }
}

extension AccountTypeIcon on AccountType? {
  IconData get icon => switch (this) {
    AccountType.savings => Icons.account_balance_outlined,
    AccountType.creditCard => Icons.credit_card,
    AccountType.wallet => Icons.account_balance_wallet_outlined,
    null => Icons.help_outline,
  };
}

/// Where the balance comes from, for a list.
String describeReport(Account account) {
  final balance = account.balance;
  if (balance == null) {
    return account.type == AccountType.creditCard ? 'Limit not reported' : 'Balance not reported';
  }
  final date = formatDate(balance.reportedAt);
  return balance.isEstimated ? 'Estimated · last reported $date' : 'Reported $date';
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
    child: Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    ),
  );
}
