import 'package:material_ui/material_ui.dart';

import '../../data/app_database.dart';
import '../../sms/sms_reader.dart';
import '../../parsing/categorise.dart';
import '../../ui/app_colors.dart';
import '../../ui/app_icons.dart';
import '../../ui/app_page.dart';
import '../../ui/app_theme.dart';
import '../../ui/glass.dart';
import '../../ui/rolling_amount.dart';
import 'category_picker.dart';
import 'transaction_format.dart';
import 'transaction_list_controller.dart';

class TransactionDetailScreen extends StatefulWidget {
  const TransactionDetailScreen({
    super.key,
    required this.transaction,
    required this.reader,
    required this.database,
    required this.controller,
  });

  final SavedTransaction transaction;
  final SmsReader reader;
  final AppDatabase database;
  final TransactionListController controller;

  @override
  State<TransactionDetailScreen> createState() => _TransactionDetailScreenState();
}

class _TransactionDetailScreenState extends State<TransactionDetailScreen> {
  late final _message = _readMessage();
  late final _related = _readRelated();
  late var _duplicates = widget.database.duplicatesOf(widget.transaction.id);

  /// The original text comes from the inbox each time, because it is never saved.
  Future<String?> _readMessage() async {
    final smsId = widget.transaction.smsId;
    if (smsId == null) return null;
    final sms = await widget.reader.getMessage(smsId);
    // Android can reuse an id, and the database keeps times to the second.
    final isSame =
        sms != null && _seconds(sms.receivedAt) == _seconds(widget.transaction.receivedAt);
    return isSame ? sms.body : null;
  }

  int _seconds(DateTime time) => time.millisecondsSinceEpoch ~/ 1000;

  Future<SavedTransaction?> _readRelated() async {
    final id = widget.transaction.relatedTo;
    return id == null ? null : widget.database.transactionById(id);
  }

  Future<void> _separate(SavedTransaction duplicate) async {
    await widget.database.separateTransaction(duplicate.id);
    if (!mounted) return;
    setState(() {
      _duplicates = widget.database.duplicatesOf(widget.transaction.id);
    });
  }

  void _open(SavedTransaction transaction) => Navigator.pushReplacement<void, void>(
    context,
    AppRoute(
      TransactionDetailScreen(
        transaction: transaction,
        reader: widget.reader,
        database: widget.database,
        controller: widget.controller,
      ),
    ),
  );

  Future<void> _chooseCategory(Category? current) async {
    final transaction = widget.transaction;
    final choice = await pickCategory(
      context,
      title: transaction.title,
      selected: current,
      guesses: widget.controller.guessesFor(transaction),
      offerOnlyThisOne: merchantKey(transaction.merchant) != null,
    );
    if (choice != null) await widget.controller.setCategory(transaction, choice);
  }

  Widget _buildCategory() => ListenableBuilder(
    listenable: widget.controller,
    builder: (context, _) {
      final category = widget.controller.categoryOf(widget.transaction);
      if (!widget.transaction.needsCategory) {
        // A refund takes the category of its payment.
        if (category == null) return const SizedBox.shrink();
        return Panel(children: [_Field('Category', category.label)]);
      }
      return Panel(
        children: [
          AppRow(
            onTap: () => _chooseCategory(category),
            leading: IconOrb(category.icon, color: category.color),
            title: category?.label ?? 'Choose category',
            subtitle: widget.controller.isSuggested(widget.transaction)
                ? 'Suggested. Tap to confirm or change.'
                : null,
            trailing: const RowArrow(),
          ),
        ],
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final transaction = widget.transaction;
    final colors = AppColors.of(context);
    final safe = MediaQuery.paddingOf(context);
    final account =
        widget.controller.accountOf(transaction)?.label ??
        (transaction.account == null ? null : '•• ${transaction.account}');
    return AppPage(
      bar: const PageBar(),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, safe.top + pageTopUnderBar, 16, safe.bottom + 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 0, 6, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(header: true, child: Text(transaction.title, style: AppText.heading)),
                RollingAmount(transaction.signedAmount, style: AppText.pageAmount),
                Text(
                  '${transaction.kindLabel} · ${formatDate(transaction.occurredAt)}',
                  style: AppText.body.copyWith(color: colors.soft),
                ),
              ],
            ),
          ),
          if (transaction.needsReview)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Glass(
                color: colors.danger.withValues(alpha: 0.14),
                padding: const EdgeInsets.all(16),
                child: const Text(
                  'Needs review: the app wasn’t sure about the amount or whether it was paid or '
                  'received. Compare it with the message below.',
                ),
              ),
            ),
          _buildCategory(),
          const SizedBox(height: 12),
          Panel(
            children: [
              if (account != null) _Field('Account', account),
              if (transaction.reference case final reference?) _Field('Reference', reference),
              _Field('Source', switch (transaction.source) {
                TransactionSource.sms => 'SMS from ${transaction.sender}',
                TransactionSource.notification => 'Notification',
                TransactionSource.manual => 'Added by you',
              }),
            ],
          ),
          FutureBuilder(
            future: _related,
            builder: (context, snapshot) {
              final related = snapshot.data;
              if (related == null) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Panel(
                  children: [
                    AppRow(
                      onTap: () => _open(related),
                      leading: const IconOrb(AppIcons.arrowsLeftRightBold),
                      title: transaction.isSelfTransfer
                          ? 'Other half of this transfer'
                          : 'Original payment',
                      subtitle: '${related.title} · ${formatDate(related.occurredAt)}',
                      trailing: Text(related.signedAmount, style: AppText.amount),
                    ),
                  ],
                ),
              );
            },
          ),
          FutureBuilder(
            future: _duplicates,
            builder: (context, snapshot) {
              final duplicates = snapshot.data ?? const <SavedTransaction>[];
              return Padding(
                padding: EdgeInsets.only(top: duplicates.isEmpty ? 0 : 12),
                child: Panel(
                  children: [
                    for (final duplicate in duplicates)
                      AppRow(
                        maxTitleLines: 2,
                        title: duplicate.isCashEntry
                            ? 'Also added by you'
                            : 'Also reported by ${duplicate.sender}',
                        subtitle:
                            '${duplicate.merchant == null ? '' : '${duplicate.merchant} · '}'
                            '${duplicate.signedAmount}\n'
                            '${formatDateTime(duplicate.receivedAt)}',
                        trailing: PillButton('Separate', onPressed: () => _separate(duplicate)),
                      ),
                  ],
                ),
              );
            },
          ),
          if (transaction.source == TransactionSource.sms) ...[
            const SectionHeading('Original message'),
            Glass(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  FutureBuilder(
                    future: _message,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState != ConnectionState.done) {
                        return const SizedBox.shrink();
                      }
                      if (snapshot.hasError) return const Text('Couldn’t read the message.');
                      final body = snapshot.data;
                      return body == null
                          ? const Text('This message is no longer in your SMS inbox.')
                          : SelectableText(body, style: AppText.body.copyWith(color: colors.ink));
                    },
                  ),
                  Text(
                    'Received ${formatDateTime(transaction.receivedAt)}',
                    style: AppText.small.copyWith(color: colors.soft),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 2),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        Text(label, style: AppText.body.copyWith(color: AppColors.of(context).soft)),
        Expanded(
          child: Text(value, textAlign: TextAlign.end, style: AppText.row.copyWith(fontSize: 14)),
        ),
      ],
    ),
  );
}
