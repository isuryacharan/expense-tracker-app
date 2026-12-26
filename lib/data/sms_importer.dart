import 'dart:isolate';

import 'package:drift/drift.dart';

import '../parsing/categorise.dart';
import '../parsing/match_transactions.dart';
import '../parsing/parse_transaction.dart';
import '../sms/sms_message.dart';
import '../sms/sms_reader.dart';
import 'app_database.dart';

typedef _Parsed = ({
  List<TransactionsCompanion> rows,
  List<(String, DateTime)> notTransactions,
  List<BalanceReportsCompanion> balances,
});

/// Android returned an empty inbox, although there were messages before. Privacy settings can do this
/// while the permission still counts as granted.
class InboxHidden implements Exception {}

/// Copies transactions from the SMS inbox into the database.
class SmsImporter {
  SmsImporter(this._reader, this._database);

  static const _batchSize = 300;

  /// Reads a little further back than needed, in case messages were saved out of order.
  static const _overlap = Duration(days: 1);

  final SmsReader _reader;
  final AppDatabase _database;
  Future<void> _queue = Future.value();

  /// Reads the whole inbox the first time and after a parser change, then only newer messages.
  /// Runs one at a time, and is safe to repeat after being interrupted.
  Future<void> import() {
    final run = _queue.then((_) => _import());
    _queue = run.catchError((Object _) {});
    return run;
  }

  Future<void> _import() async {
    final state = await _database.importState();
    final isCurrent = state != null && state.parserVersion == parserVersion;
    final since = isCurrent ? state.importedUpTo.subtract(_overlap) : null;

    final parsed = <_Parsed>[];
    DateTime? newest;
    var offset = 0;
    while (true) {
      final batch = await _reader.getMessages(since: since, limit: _batchSize, offset: offset);
      if (batch.isEmpty) break;
      newest ??= batch.first.receivedAt;
      // Parsing many messages would freeze the screen. A few are done before an isolate starts.
      parsed.add(batch.length < 50 ? _parse(batch) : await _parseInBackground(batch));
      if (batch.length < _batchSize) break;
      offset += batch.length;
    }

    // The newest message is always read again, so finding nothing at all is suspicious.
    if (newest == null &&
        state != null &&
        (await _reader.getMessages(limit: 1, offset: 0)).isEmpty) {
      throw InboxHidden();
    }

    // One transaction, so the app updates its screens once instead of after every batch.
    await _database.transaction(() async {
      for (final (:rows, :notTransactions, balances: _) in parsed) {
        await _database.saveSmsTransactions(rows, notTransactions: notTransactions);
      }
      final balances = [for (final batch in parsed) ...batch.balances];
      if (balances.isNotEmpty || since == null) {
        await _database.saveBalanceReports(balances, replaceAll: since == null);
      }
      await _database.updateMatches();
      var importedUpTo = newest ?? state?.importedUpTo;
      if (importedUpTo != null) {
        // A message with a wrong, future time must not make later imports skip real ones.
        final now = DateTime.now();
        if (importedUpTo.isAfter(now)) importedUpTo = now;
        await _database.saveImportState(importedUpTo: importedUpTo, parserVersion: parserVersion);
      }
    });
  }

  static Future<_Parsed> _parseInBackground(List<SmsMessage> messages) =>
      Isolate.run(() => _parse(messages));

  static _Parsed _parse(List<SmsMessage> messages) {
    final rows = <TransactionsCompanion>[];
    final notTransactions = <(String, DateTime)>[];
    final balances = <BalanceReportsCompanion>[];
    for (final sms in messages) {
      final parsed = parseTransaction(
        sender: sms.sender,
        body: sms.body,
        receivedAt: sms.receivedAt,
      );
      if (parsed == null) {
        notTransactions.add((sms.id!, sms.receivedAt));
        final report = parseBalance(sender: sms.sender, body: sms.body);
        if (report != null) {
          balances.add(
            BalanceReportsCompanion.insert(
              smsId: sms.id!,
              receivedAt: sms.receivedAt,
              bank: Value(report.bank),
              account: Value(report.number),
              accountType: Value(report.type),
              linkedCard: Value(report.linkedCard),
              balanceMinor: report.balanceMinor!,
            ),
          );
        }
        continue;
      }
      rows.add(
        TransactionsCompanion.insert(
          amountMinor: parsed.amountMinor,
          currency: parsed.currency,
          direction: parsed.direction,
          kind: parsed.kind,
          merchant: Value(parsed.merchant),
          account: Value(parsed.account),
          bank: Value(parsed.accountDetails.bank),
          accountType: Value(parsed.accountDetails.type),
          linkedCard: Value(parsed.accountDetails.linkedCard),
          balanceMinor: Value(parsed.accountDetails.balanceMinor),
          reference: Value(parsed.reference),
          occurredAt: parsed.occurredAt,
          needsReview: parsed.needsReview,
          source: TransactionSource.sms,
          smsId: Value(sms.id),
          sender: Value(sms.sender),
          receivedAt: sms.receivedAt,
          template: Value(messageTemplate(sms.body)),
          wordingCategory: Value(categoryFromWording(sms.body)),
        ),
      );
    }
    return (rows: rows, notTransactions: notTransactions, balances: balances);
  }
}
