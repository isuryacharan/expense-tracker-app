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

/// Every account that the messages mention, with its balance. Several can be selected and merged.
class AccountsScreen extends StatefulWidget {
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
  State<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends State<AccountsScreen> {
  /// Keys of the selected accounts. Null when not selecting.
  Set<String>? _selectedKeys;

  TransactionListController get controller => widget.controller;

  /// Leaves out accounts that disappeared since they were selected.
  List<Account> get _selected => [
    for (final account in controller.accounts)
      if (_selectedKeys?.contains(account.key) ?? false) account,
  ];

  void _toggle(Account account) => setState(() {
    final keys = _selectedKeys ??= {};
    if (!keys.remove(account.key)) keys.add(account.key);
  });

  void _stopSelecting() => setState(() => _selectedKeys = null);

  Future<void> _merge() async {
    final selected = _selected;
    final kept = await showDialog<Account>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text('Merge ${selected.length} accounts'),
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text(
              'Which one do you want to keep? The others become part of it. You can separate them '
              'again from its page.',
            ),
          ),
          for (final account in selected)
            ListTile(
              leading: Icon(account.type.icon),
              title: Text(account.label),
              subtitle: account.type == null ? null : Text(account.type!.label),
              onTap: () => Navigator.pop(context, account),
            ),
        ],
      ),
    );
    if (kept == null) return;
    await widget.database.mergeAccounts([
      for (final account in selected)
        if (account.key != kept.key) account.key,
    ], into: kept.key);
    if (mounted) _stopSelecting();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    // Back ends the selection instead of closing the app.
    canPop: _selectedKeys == null,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _stopSelecting();
    },
    child: Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: ListenableBuilder(listenable: controller, builder: (context, _) => _buildAppBar()),
      ),
      body: TransactionsBody(controller: controller, builder: (context, _) => _buildList(context)),
    ),
  );

  Widget _buildAppBar() {
    if (_selectedKeys == null) {
      return AppBar(
        title: const Text('Accounts'),
        actions: [
          if (controller.accounts.length > 1)
            TextButton(
              onPressed: () => setState(() => _selectedKeys = {}),
              child: const Text('Select'),
            ),
        ],
      );
    }
    final count = _selected.length;
    return AppBar(
      leading: IconButton(
        onPressed: _stopSelecting,
        tooltip: 'Stop selecting',
        icon: const Icon(Icons.close),
      ),
      title: Text(count == 0 ? 'Select accounts' : '$count selected'),
      actions: [TextButton(onPressed: count < 2 ? null : _merge, child: const Text('Merge'))],
    );
  }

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

  void _open(Account account) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => AccountDetailScreen(
        accountKey: account.key,
        reader: widget.reader,
        database: widget.database,
        controller: controller,
      ),
    ),
  );

  Widget _row(BuildContext context, Account account) {
    final theme = Theme.of(context);
    final balance = account.balance;
    final owed = account.owedMinor;
    final isCard = account.type == AccountType.creditCard;
    final isSelecting = _selectedKeys != null;
    final isSelected = _selectedKeys?.contains(account.key) ?? false;
    return ListTile(
      selected: isSelected,
      leading: isSelecting
          ? Checkbox(value: isSelected, onChanged: (_) => _toggle(account))
          : Icon(account.type.icon),
      onLongPress: () => _toggle(account),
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
      onTap: () => isSelecting ? _toggle(account) : _open(account),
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
