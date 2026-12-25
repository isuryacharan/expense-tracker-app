import 'package:drift/drift.dart';

import '../parsing/match_transactions.dart';
import '../parsing/parsed_transaction.dart';

part 'app_database.g.dart';

enum TransactionSource { sms, notification, manual }

/// One row per message or entry. Message text is never stored, only a link to the SMS.
@DataClassName('SavedTransaction')
class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Paise for INR, hundredths of the unit for other currencies.
  IntColumn get amountMinor => integer()();
  TextColumn get currency => text()();
  TextColumn get direction => textEnum<Direction>()();
  TextColumn get kind => textEnum<TransactionKind>()();
  TextColumn get merchant => text().nullable()();
  TextColumn get account => text().nullable()();
  TextColumn get reference => text().nullable()();
  DateTimeColumn get occurredAt => dateTime()();
  BoolColumn get needsReview => boolean()();
  TextColumn get source => textEnum<TransactionSource>()();

  /// Row in the phone's inbox. Android can reuse an id after a message is deleted, so it only
  /// identifies a message together with [receivedAt].
  TextColumn get smsId => text().nullable()();
  TextColumn get sender => text().nullable()();
  DateTimeColumn get receivedAt => dateTime()();
  TextColumn get template => text().nullable()();

  // Set by matchTransactions, and worked out again after every import.
  IntColumn get duplicateOf => integer().nullable()();
  IntColumn get relatedTo => integer().nullable()();
  BoolColumn get isSelfTransfer => boolean().withDefault(const Constant(false))();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {smsId, receivedAt},
  ];
}

/// A single row that remembers how far the inbox has been imported.
class ImportStates extends Table {
  IntColumn get id => integer().withDefault(const Constant(0))();
  DateTimeColumn get importedUpTo => dateTime()();
  IntColumn get parserVersion => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(tables: [Transactions, ImportStates])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  /// Everything except duplicates, newest first.
  Stream<List<SavedTransaction>> watchTransactions() =>
      (select(transactions)
            ..where((t) => t.duplicateOf.isNull())
            ..orderBy([
              (t) => OrderingTerm.desc(t.occurredAt),
              (t) => OrderingTerm.desc(t.receivedAt),
              (t) => OrderingTerm.desc(t.id),
            ]))
          .watch();

  Future<SavedTransaction?> transactionById(int id) =>
      (select(transactions)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<SavedTransaction>> duplicatesOf(int id) =>
      (select(transactions)..where((t) => t.duplicateOf.equals(id))).get();

  /// Adds a cash entry, or changes the one with [id]. [description] says what it was for.
  Future<void> saveCashEntry({
    int? id,
    required int amountMinor,
    required Direction direction,
    required String? description,
    required DateTime occurredAt,
  }) async {
    if (id != null) {
      await (update(transactions)..where((t) => _isCashEntry(t, id))).write(
        TransactionsCompanion(
          amountMinor: Value(amountMinor),
          direction: Value(direction),
          merchant: Value(description),
          occurredAt: Value(occurredAt),
        ),
      );
      return;
    }
    await into(transactions).insert(
      TransactionsCompanion.insert(
        amountMinor: amountMinor,
        currency: 'INR',
        direction: direction,
        kind: TransactionKind.payment,
        merchant: Value(description),
        occurredAt: occurredAt,
        needsReview: false,
        source: TransactionSource.manual,
        receivedAt: DateTime.now(),
      ),
    );
  }

  Future<void> deleteCashEntry(int id) =>
      (delete(transactions)..where((t) => _isCashEntry(t, id))).go();

  /// SMS transactions are read-only.
  Expression<bool> _isCashEntry($TransactionsTable t, int id) =>
      t.id.equals(id) & t.source.equalsValue(TransactionSource.manual);

  Future<ImportState?> importState() => select(importStates).getSingleOrNull();

  Future<void> saveImportState({required DateTime importedUpTo, required int parserVersion}) =>
      into(importStates).insertOnConflictUpdate(
        ImportStatesCompanion.insert(
          id: const Value(0),
          importedUpTo: importedUpTo,
          parserVersion: parserVersion,
        ),
      );

  /// Adds SMS transactions, updating the ones that were imported before. [notTransactions] are
  /// messages that an older parser may have accepted.
  Future<void> saveSmsTransactions(
    List<TransactionsCompanion> rows, {
    Iterable<(String smsId, DateTime receivedAt)> notTransactions = const [],
  }) => batch((batch) {
    for (final row in rows) {
      batch.insert(
        transactions,
        row,
        onConflict: DoUpdate((_) => row, target: [transactions.smsId, transactions.receivedAt]),
      );
    }
    for (final (smsId, receivedAt) in notTransactions) {
      batch.deleteWhere(
        transactions,
        (t) => t.smsId.equals(smsId) & t.receivedAt.equals(receivedAt),
      );
    }
  });

  /// Works out duplicates, refunds and self-transfers for everything saved so far. Cash entries
  /// are left out, because an equal amount in an SMS is a different transaction.
  Future<void> updateMatches() => transaction(() async {
    final rows = await (select(
      transactions,
    )..where((t) => t.source.equalsValue(TransactionSource.manual).not())).get();
    final matches = matchTransactions(
      rows.map(
        (row) => MatchCandidate(
          id: row.id,
          amountMinor: row.amountMinor,
          currency: row.currency,
          direction: row.direction,
          kind: row.kind,
          merchant: row.merchant,
          account: row.account,
          reference: row.reference,
          receivedAt: row.receivedAt,
          template: row.template,
        ),
      ),
    );
    await batch((batch) {
      for (final row in rows) {
        final match = matches[row.id] ?? const TransactionMatch();
        if (row.duplicateOf == match.duplicateOf &&
            row.relatedTo == match.relatedTo &&
            row.isSelfTransfer == match.isSelfTransfer) {
          continue;
        }
        batch.update(
          transactions,
          TransactionsCompanion(
            duplicateOf: Value(match.duplicateOf),
            relatedTo: Value(match.relatedTo),
            isSelfTransfer: Value(match.isSelfTransfer),
          ),
          where: (t) => t.id.equals(row.id),
        );
      }
    });
  });
}
