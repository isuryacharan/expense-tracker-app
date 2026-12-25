import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';

import '../../data/app_database.dart';
import '../../parsing/accounts.dart';
import '../../parsing/parse_transaction.dart';
import '../../parsing/parsed_transaction.dart';
import '../../sms/sms_reader.dart';
import '../transactions/merge_selection.dart';
import '../transactions/transaction_format.dart';
import '../transactions/transaction_list_controller.dart';
import '../transactions/transaction_rows.dart';
import 'accounts_screen.dart';

/// One account's balance, settings and transactions.
class AccountDetailScreen extends StatefulWidget {
  const AccountDetailScreen({
    super.key,
    required this.accountKey,
    required this.reader,
    required this.database,
    required this.controller,
  });

  final String accountKey;
  final SmsReader reader;
  final AppDatabase database;
  final TransactionListController controller;

  @override
  State<AccountDetailScreen> createState() => _AccountDetailScreenState();
}

class _AccountDetailScreenState extends State<AccountDetailScreen> with MergeSelection {
  @override
  AppDatabase get database => widget.database;
  @override
  TransactionListController get controller => widget.controller;
  String get accountKey => widget.accountKey;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final account = controller.accounts.where((account) => account.key == accountKey).firstOrNull;
      if (account == null) {
        return Scaffold(
          appBar: AppBar(),
          body: const Center(child: Text('This account isn’t here any more.')),
        );
      }
      final transactions = controller.transactionsOf(accountKey);
      return buildSelectionScope(
        child: Scaffold(
          appBar: selectedIds != null
              ? buildSelectionAppBar()
              : AppBar(
                  title: Text(account.label),
                  actions: [
                    if (transactions.length > 1) buildSelectButton(),
                    _menu(context, account),
                  ],
                ),
          body: Column(
            children: [
              _Summary(account),
              if (account.type == null)
                ListTile(
                  leading: const Icon(Icons.help_outline),
                  title: const Text('Choose type'),
                  subtitle: const Text('The messages don’t say what kind of account this is.'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _chooseType(context, account),
                ),
              if (account.type == AccountType.creditCard && account.creditLimitMinor == null)
                ListTile(
                  leading: const Icon(Icons.credit_card),
                  title: const Text('Enter total limit'),
                  subtitle: const Text('Then the app can estimate what you owe.'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _editLimit(context, account),
                ),
              for (final MapEntry(:key, value: label) in account.merged.entries)
                ListTile(
                  title: Text('Includes $label'),
                  trailing: TextButton(
                    onPressed: () => database.separateAccount(key),
                    child: const Text('Separate'),
                  ),
                ),
              const Divider(height: 1),
              Expanded(
                child: transactions.isEmpty
                    ? const Center(child: Text('No transactions in this account.'))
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

  Widget _menu(BuildContext context, Account account) => PopupMenuButton<VoidCallback>(
    tooltip: 'Account options',
    onSelected: (action) => action(),
    itemBuilder: (_) => [
      PopupMenuItem(value: () => _rename(context, account), child: const Text('Rename')),
      PopupMenuItem(value: () => _chooseType(context, account), child: const Text('Change type')),
      if (account.type == AccountType.creditCard)
        PopupMenuItem(value: () => _editLimit(context, account), child: const Text('Total limit')),
      if (controller.accounts.length > 1)
        PopupMenuItem(value: () => _merge(context, account), child: const Text('Merge into…')),
      PopupMenuItem(
        value: () => _save(AccountSettingsCompanion(isHidden: Value(!account.isHidden))),
        child: Text(account.isHidden ? 'Show' : 'Hide'),
      ),
    ],
  );

  Future<void> _save(AccountSettingsCompanion settings) =>
      database.saveAccountSettings(accountKey, settings);

  Future<void> _rename(BuildContext context, Account account) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _TextDialog(
        title: 'Rename account',
        label: 'Name',
        initial: account.label,
        help: 'Leave it empty to use the bank’s name.',
      ),
    );
    if (name != null) {
      await _save(AccountSettingsCompanion(name: Value(name.isEmpty ? null : name)));
    }
  }

  Future<void> _editLimit(BuildContext context, Account account) async {
    final limit = account.creditLimitMinor;
    final text = await showDialog<String>(
      context: context,
      builder: (_) => _TextDialog(
        title: 'Total credit limit',
        label: 'Limit in ₹',
        initial: limit == null ? '' : '${limit ~/ 100}',
        help: 'Leave it empty to remove it.',
        isAmount: true,
      ),
    );
    if (text != null) {
      await _save(AccountSettingsCompanion(creditLimitMinor: Value(parseTypedAmount(text))));
    }
  }

  Future<void> _chooseType(BuildContext context, Account account) async {
    final type = await showDialog<AccountType>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Account type'),
        children: [
          for (final type in AccountType.values)
            ListTile(
              leading: Icon(type.icon),
              title: Text(type.label),
              subtitle: type == AccountType.savings
                  ? const Text('Also for debit cards and current accounts')
                  : null,
              selected: type == account.type,
              onTap: () => Navigator.pop(context, type),
            ),
        ],
      ),
    );
    if (type != null) await _save(AccountSettingsCompanion(type: Value(type)));
  }

  Future<void> _merge(BuildContext context, Account account) async {
    final target = await showDialog<Account>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text('Merge ${account.label} into'),
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text(
              'For the same money under two numbers, such as a debit card and its savings account. '
              'You can separate them again.',
            ),
          ),
          for (final other in controller.accounts)
            if (other.key != account.key)
              ListTile(
                leading: Icon(other.type.icon),
                title: Text(other.label),
                onTap: () => Navigator.pop(context, other),
              ),
        ],
      ),
    );
    if (target == null) return;
    // This account stops existing on its own, so its page closes first.
    if (context.mounted) Navigator.pop(context);
    await database.mergeAccounts([accountKey], into: target.key);
  }
}

class _Summary extends StatelessWidget {
  const _Summary(this.account);

  final Account account;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final balance = account.balance;
    final owed = account.owedMinor;
    final isCard = account.type == AccountType.creditCard;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          spacing: 4,
          children: [
            Text(isCard ? 'Available limit' : 'Balance', style: muted),
            FittedBox(
              child: Text(
                balance == null ? 'Not reported' : formatTotal(balance.minor),
                style: theme.textTheme.displaySmall,
              ),
            ),
            if (owed != null)
              Text('About ${formatTotal(owed)} owed', style: theme.textTheme.titleMedium),
            Text(_explain(balance), style: muted, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  String _explain(AccountBalance? balance) {
    if (balance == null) return 'None of the messages mention it.';
    final date = formatDateTime(balance.reportedAt);
    if (!balance.isEstimated) return 'Reported $date';
    final count = balance.laterPayments;
    return 'Estimated: ${formatTotal(balance.reportedMinor)} reported $date, then '
        '${count == 1 ? '1 transaction' : '$count transactions'}';
  }
}

class _TextDialog extends StatefulWidget {
  const _TextDialog({
    required this.title,
    required this.label,
    required this.initial,
    required this.help,
    this.isAmount = false,
  });

  final String title;
  final String label;
  final String initial;
  final String help;
  final bool isAmount;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final _text = TextEditingController(text: widget.initial);
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() {
    final text = _text.text.trim();
    if (widget.isAmount && text.isNotEmpty && parseTypedAmount(text) == null) {
      setState(() => _error = 'Enter an amount, such as 100000');
      return;
    }
    Navigator.pop(context, text);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextField(
      controller: _text,
      autofocus: true,
      maxLength: widget.isAmount ? null : 40,
      keyboardType: widget.isAmount
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      decoration: InputDecoration(
        labelText: widget.label,
        helperText: widget.help,
        errorText: _error,
      ),
      onSubmitted: (_) => _save(),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      FilledButton(onPressed: _save, child: const Text('Save')),
    ],
  );
}
