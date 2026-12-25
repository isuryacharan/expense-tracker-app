import 'package:material_ui/material_ui.dart';

import '../../data/app_database.dart';
import '../../parsing/accounts.dart';
import '../../parsing/parsed_transaction.dart';
import '../../sms/sms_reader.dart';
import '../../ui/app_icons.dart';
import '../../ui/app_page.dart';
import '../../ui/app_sheet.dart';
import '../../ui/glass.dart';
import '../notice.dart';
import '../transactions/transaction_list_controller.dart';
import '../transactions/transactions_body.dart';
import 'account_card.dart';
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
  bool _showsHidden = false;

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
    final kept = await showAppSheet<Account>(
      context,
      title: 'Merge ${selected.length} accounts',
      text:
          'Which one do you want to keep? The others become part of it. You can separate them '
          'again from its page.',
      children: (context) => [
        for (final account in selected)
          AppRow(
            leading: IconOrb(account.type.icon, color: account.look.$1),
            title: account.label,
            subtitle: account.type?.label,
            onTap: () => Navigator.pop(context, account),
          ),
      ],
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
    child: Stack(
      children: [
        Positioned.fill(
          child: TransactionsBody(
            controller: controller,
            builder: (context, _) => _buildList(context),
          ),
        ),
        Positioned(
          top: MediaQuery.paddingOf(context).top + pageTop,
          left: 16,
          right: 16,
          child: ListenableBuilder(listenable: controller, builder: (context, _) => _buildBar()),
        ),
      ],
    ),
  );

  Widget _buildBar() {
    if (_selectedKeys == null) {
      return PageBar(
        showBack: false,
        actions: [
          if (controller.accounts.length > 1)
            PillButton('Select', onPressed: () => setState(() => _selectedKeys = {})),
        ],
      );
    }
    final count = _selected.length;
    return SelectionBar(
      title: count == 0 ? 'Select accounts' : '$count selected',
      onStop: _stopSelecting,
      onMerge: count < 2 ? null : _merge,
    );
  }

  Widget _buildList(BuildContext context) {
    final shown = controller.accounts.where((account) => !account.isHidden);
    final hidden = controller.accounts.where((account) => account.isHidden).toList();
    final safe = MediaQuery.paddingOf(context);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        16,
        safe.top + pageTop,
        16,
        safe.bottom + tabsHeight + tabsMargin * 2 + 12,
      ),
      children: [
        const PageTitle('Accounts'),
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
            SectionHeading(heading, padding: const EdgeInsets.fromLTRB(6, 16, 6, 10)),
            for (final account in accounts) _card(account),
          ],
        if (hidden.isNotEmpty) ...[
          const SizedBox(height: 8),
          Center(
            child: PillButton(
              'Hidden (${hidden.length})',
              icon: _showsHidden ? AppIcons.eyeBold : AppIcons.eyeSlashBold,
              onPressed: () => setState(() => _showsHidden = !_showsHidden),
            ),
          ),
          const SizedBox(height: 12),
          if (_showsHidden)
            for (final account in hidden) Opacity(opacity: 0.7, child: _card(account)),
        ],
      ],
    );
  }

  void _open(Account account) => Navigator.push<void>(
    context,
    AppRoute(
      AccountDetailScreen(
        accountKey: account.key,
        reader: widget.reader,
        database: widget.database,
        controller: controller,
      ),
    ),
  );

  Widget _card(Account account) {
    final keys = _selectedKeys;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AccountHero(
        account,
        child: AccountCard(
          account,
          isSelected: keys?.contains(account.key),
          onTap: () => keys != null ? _toggle(account) : _open(account),
          onLongPress: () => _toggle(account),
        ),
      ),
    );
  }
}

/// Carries a card between the list and the account's page.
class AccountHero extends StatelessWidget {
  const AccountHero(this.account, {super.key, required this.child});

  final Account account;
  final Widget child;

  @override
  Widget build(BuildContext context) => Hero(
    tag: 'account ${account.key}',
    // On its way, the card has no page around it to give it a text style.
    flightShuttleBuilder: (_, _, _, _, _) => Material(
      type: MaterialType.transparency,
      child: FittedBox(
        child: SizedBox(width: MediaQuery.sizeOf(context).width - 32, child: AccountCard(account)),
      ),
    ),
    child: child,
  );
}
