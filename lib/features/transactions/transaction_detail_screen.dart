import 'package:material_ui/material_ui.dart';

import '../../data/app_database.dart';
import '../../sms/sms_reader.dart';
import '../../parsing/categorise.dart';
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

  void _open(SavedTransaction transaction) => Navigator.pushReplacement(
    context,
    MaterialPageRoute<void>(
      builder: (_) => TransactionDetailScreen(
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
        return _Field('Category', category?.label);
      }
      return Card(
        child: ListTile(
          onTap: () => _chooseCategory(category),
          leading: Icon(category?.icon ?? Icons.label_outline),
          title: Text(category?.label ?? 'Choose category'),
          subtitle: widget.controller.isSuggested(widget.transaction)
              ? const Text('Suggested. Tap to confirm or change.')
              : null,
          trailing: const Icon(Icons.chevron_right),
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final transaction = widget.transaction;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Details')),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 8, 16, MediaQuery.paddingOf(context).bottom + 24),
        children: [
          Text(transaction.signedAmount, style: theme.textTheme.headlineMedium),
          Text(transaction.title, style: theme.textTheme.titleMedium),
          const SizedBox(height: 16),
          if (transaction.needsReview)
            Card(
              color: theme.colorScheme.errorContainer,
              child: const Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'Needs review: the app wasn’t sure about the amount or whether it was paid or '
                  'received. Compare it with the message below.',
                ),
              ),
            ),
          _buildCategory(),
          _Field('Type', transaction.kindLabel),
          _Field('Date', formatDate(transaction.occurredAt)),
          _Field(
            'Account',
            widget.controller.accountOf(transaction)?.label ??
                (transaction.account == null ? null : '•• ${transaction.account}'),
          ),
          _Field('Reference', transaction.reference),
          _Field('Source', switch (transaction.source) {
            TransactionSource.sms => 'SMS from ${transaction.sender}',
            TransactionSource.notification => 'Notification',
            TransactionSource.manual => 'Added by you',
          }),
          FutureBuilder(
            future: _related,
            builder: (context, snapshot) {
              final related = snapshot.data;
              if (related == null) return const SizedBox.shrink();
              return Card(
                child: ListTile(
                  onTap: () => _open(related),
                  title: Text(
                    transaction.isSelfTransfer ? 'Other half of this transfer' : 'Original payment',
                  ),
                  subtitle: Text('${related.title} · ${formatDate(related.occurredAt)}'),
                  trailing: Text(related.signedAmount),
                ),
              );
            },
          ),
          FutureBuilder(
            future: _duplicates,
            builder: (context, snapshot) => Column(
              children: [
                for (final duplicate in snapshot.data ?? const <SavedTransaction>[])
                  Card(
                    child: ListTile(
                      title: Text(
                        duplicate.isCashEntry
                            ? 'Also added by you'
                            : 'Also reported by ${duplicate.sender}',
                      ),
                      subtitle: Text(
                        '${duplicate.merchant == null ? '' : '${duplicate.merchant} · '}'
                        '${duplicate.signedAmount}\n'
                        '${formatDateTime(duplicate.receivedAt)}',
                      ),
                      trailing: TextButton(
                        onPressed: () => _separate(duplicate),
                        child: const Text('Separate'),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (transaction.source == TransactionSource.sms) ...[
            const Divider(height: 32),
            Text(
              'Original message, received ${formatDateTime(transaction.receivedAt)}',
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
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
                    : SelectableText(body);
              },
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
  final String? value;

  @override
  Widget build(BuildContext context) {
    final value = this.value;
    if (value == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          SizedBox(
            width: 112,
            child: Text(label, style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
