import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';

import '../../data/app_database.dart';
import '../../parsing/accounts.dart';
import '../../parsing/parse_transaction.dart';
import '../../parsing/parsed_transaction.dart';
import '../../sms/sms_reader.dart';
import '../../ui/app_colors.dart';
import '../../ui/app_icons.dart';
import '../../ui/app_page.dart';
import '../../ui/app_sheet.dart';
import '../../ui/app_theme.dart';
import '../../ui/glass.dart';
import '../transactions/merge_selection.dart';
import '../transactions/transaction_format.dart';
import '../transactions/transaction_list_controller.dart';
import '../transactions/transaction_rows.dart';
import 'account_card.dart';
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
        return const AppPage(
          ground: Ground.accounts,
          bar: PageBar(),
          body: Center(child: Text('This account isn’t here any more.')),
        );
      }
      final transactions = controller.transactionsOf(accountKey);
      final rows = [
        if (account.type == null)
          AppRow(
            leading: const IconOrb(AppIcons.question),
            title: 'Choose type',
            subtitle: 'The messages don’t say what kind of account this is.',
            trailing: const RowArrow(),
            onTap: () => _chooseType(context, account),
          ),
        if (account.type == AccountType.creditCard && account.creditLimitMinor == null)
          AppRow(
            leading: IconOrb(AppIcons.creditCard, color: account.look.$1),
            title: 'Enter total limit',
            subtitle: 'Then the app can estimate what you owe.',
            trailing: const RowArrow(),
            onTap: () => _editLimit(context, account),
          ),
        for (final MapEntry(:key, value: label) in account.merged.entries)
          AppRow(
            title: 'Includes $label',
            maxTitleLines: 2,
            trailing: PillButton('Separate', onPressed: () => database.separateAccount(key)),
          ),
      ];
      return buildSelectionScope(
        child: AppPage(
          ground: Ground.accounts,
          bar: selectedIds != null
              ? buildSelectionBar()
              : PageBar(
                  actions: [
                    if (transactions.length > 1) buildSelectButton(),
                    RoundButton(
                      icon: AppIcons.dotsThreeVerticalBold,
                      tooltip: 'Account options',
                      onPressed: () => _showOptions(context, account),
                    ),
                  ],
                ),
          body: TransactionRows(
            transactions: transactions,
            reader: widget.reader,
            database: database,
            controller: controller,
            showAccount: false,
            selectedIds: selectedIds,
            onToggle: toggleSelected,
            top: pageTopUnderBar,
            header: [
              AccountHero(account, child: AccountCard(account, explanation: _explain(account))),
              if (rows.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Panel(children: rows),
                ),
              if (transactions.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 32),
                  child: Center(child: Text('No transactions in this account.')),
                ),
            ],
          ),
        ),
      );
    },
  );

  String _explain(Account account) {
    final balance = account.balance;
    if (balance == null) return 'None of the messages mention it.';
    final report = _explainBalance(balance);
    return account.type == AccountType.creditCard ? 'Available · $report' : report;
  }

  String _explainBalance(AccountBalance balance) {
    final date = formatDateTime(balance.reportedAt);
    if (!balance.isEstimated) return 'Reported $date';
    final count = balance.laterPayments;
    return 'Estimated: ${formatTotal(balance.reportedMinor)} reported $date, then '
        '${count == 1 ? '1 transaction' : '$count transactions'}';
  }

  Future<void> _showOptions(BuildContext context, Account account) async {
    final action = await showAppSheet<Future<void> Function()>(
      context,
      title: account.label,
      children: (sheet) => [
        for (final (icon, label, action) in <(IconData, String, Future<void> Function())>[
          (AppIcons.pencilSimpleBold, 'Rename', () => _rename(context, account)),
          (AppIcons.tagBold, 'Change type', () => _chooseType(context, account)),
          if (account.type == AccountType.creditCard)
            (AppIcons.percentBold, 'Total limit', () => _editLimit(context, account)),
          if (controller.accounts.length > 1)
            (AppIcons.gitMergeBold, 'Merge into…', () => _merge(context, account)),
          (
            account.isHidden ? AppIcons.eyeBold : AppIcons.eyeSlashBold,
            account.isHidden ? 'Show' : 'Hide',
            () => _save(AccountSettingsCompanion(isHidden: Value(!account.isHidden))),
          ),
        ])
          AppRow(leading: IconOrb(icon), title: label, onTap: () => Navigator.pop(sheet, action)),
      ],
    );
    if (action != null && context.mounted) await action();
  }

  Future<void> _save(AccountSettingsCompanion settings) =>
      database.saveAccountSettings(accountKey, settings);

  Future<void> _rename(BuildContext context, Account account) async {
    final name = await showAppSheet<String>(
      context,
      title: 'Rename account',
      children: (_) => [
        _TextQuestion(
          label: 'Name',
          initial: account.label,
          help: 'Leave it empty to use the bank’s name.',
        ),
      ],
    );
    if (name != null) {
      await _save(AccountSettingsCompanion(name: Value(name.isEmpty ? null : name)));
    }
  }

  Future<void> _editLimit(BuildContext context, Account account) async {
    final limit = account.creditLimitMinor;
    final text = await showAppSheet<String>(
      context,
      title: 'Total credit limit',
      children: (_) => [
        _TextQuestion(
          label: 'Limit in ₹',
          initial: limit == null ? '' : '${limit ~/ 100}',
          help: 'Leave it empty to remove it.',
          isAmount: true,
        ),
      ],
    );
    if (text != null) {
      await _save(AccountSettingsCompanion(creditLimitMinor: Value(parseTypedAmount(text))));
    }
  }

  Future<void> _chooseType(BuildContext context, Account account) async {
    final type = await showAppSheet<AccountType>(
      context,
      title: 'Account type',
      children: (context) => [
        for (final type in AccountType.values)
          AppRow(
            leading: IconOrb(type.icon),
            title: type.label,
            subtitle: type == AccountType.savings
                ? 'Also for debit cards and current accounts'
                : null,
            selected: type == account.type,
            trailing: type == account.type ? const Icon(AppIcons.checkBold, size: 18) : null,
            onTap: () => Navigator.pop(context, type),
          ),
      ],
    );
    if (type != null) await _save(AccountSettingsCompanion(type: Value(type)));
  }

  Future<void> _merge(BuildContext context, Account account) async {
    final target = await showAppSheet<Account>(
      context,
      title: 'Merge ${account.label} into',
      text:
          'For the same money under two numbers, such as a debit card and its savings account. '
          'You can separate them again.',
      children: (context) => [
        for (final other in controller.accounts)
          if (other.key != account.key)
            AppRow(
              leading: IconOrb(other.type.icon, color: other.look.$1),
              title: other.label,
              onTap: () => Navigator.pop(context, other),
            ),
      ],
    );
    if (target == null) return;
    // This account stops existing on its own, so its page closes first.
    if (context.mounted) Navigator.pop(context);
    await database.mergeAccounts([accountKey], into: target.key);
  }
}

class _TextQuestion extends StatefulWidget {
  const _TextQuestion({
    required this.label,
    required this.initial,
    required this.help,
    this.isAmount = false,
  });

  final String label;
  final String initial;
  final String help;
  final bool isAmount;

  @override
  State<_TextQuestion> createState() => _TextQuestionState();
}

class _TextQuestionState extends State<_TextQuestion> {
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
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 14),
    child: Column(
      children: [
        TextField(
          controller: _text,
          autofocus: true,
          maxLength: widget.isAmount ? null : 40,
          keyboardType: widget.isAmount
              ? const TextInputType.numberWithOptions(decimal: true)
              : TextInputType.text,
          style: AppText.row.copyWith(color: AppColors.of(context).ink),
          decoration: InputDecoration(
            labelText: widget.label,
            helperText: widget.help,
            errorText: _error,
            counterText: '',
          ),
          onSubmitted: (_) => _save(),
        ),
        const SizedBox(height: 16),
        PillButton('Save', isWide: true, isFilled: true, onPressed: _save),
      ],
    ),
  );
}
