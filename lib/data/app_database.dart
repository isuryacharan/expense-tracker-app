import 'dart:isolate';

import 'package:drift/drift.dart';

import '../parsing/accounts.dart';
import '../parsing/banks.dart';
import '../parsing/categorise.dart';
import '../parsing/match_transactions.dart';
import '../parsing/parsed_transaction.dart';
import 'account_events.dart';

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

  // Together with [account], these are an AccountDetails.
  TextColumn get bank => text().nullable()();
  TextColumn get accountType => textEnum<AccountType>().nullable()();
  TextColumn get linkedCard => text().nullable()();
  IntColumn get balanceMinor => integer().nullable()();

  /// What the owner chose for this transaction only.
  TextColumn get ownCategory => textEnum<Category>().nullable()();

  /// From categoryFromWording, saved because the message text isn't.
  TextColumn get wordingCategory => textEnum<Category>().nullable()();

  /// The owner's decision about duplicates: the id of the transaction that this one repeats, or its
  /// own id when it repeats nothing. Null leaves it to matchTransactions.
  IntColumn get ownDuplicateOf => integer().nullable()();

  // Set by matchTransactions, and worked out again after every import.
  IntColumn get duplicateOf => integer().nullable()();
  IntColumn get relatedTo => integer().nullable()();
  BoolColumn get isSelfTransfer => boolean().withDefault(const Constant(false))();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {smsId, receivedAt},
  ];
}

/// The category that the owner chose for every payment to a merchant.
class MerchantCategories extends Table {
  /// From merchantKey.
  TextColumn get merchant => text()();
  TextColumn get category => textEnum<Category>()();

  @override
  Set<Column<Object>> get primaryKey => {merchant};
}

/// Messages that report a balance without a transaction.
class BalanceReports extends Table {
  TextColumn get smsId => text()();
  DateTimeColumn get receivedAt => dateTime()();
  TextColumn get bank => text().nullable()();
  TextColumn get account => text().nullable()();
  TextColumn get accountType => textEnum<AccountType>().nullable()();
  TextColumn get linkedCard => text().nullable()();
  IntColumn get balanceMinor => integer()();

  @override
  Set<Column<Object>> get primaryKey => {smsId, receivedAt};
}

/// What the owner decided about an account. The columns are explained in AccountChoices.
@DataClassName('AccountSettingsRow')
class AccountSettings extends Table {
  /// From findAccounts.
  TextColumn get accountKey => text()();
  TextColumn get name => text().nullable()();
  TextColumn get type => textEnum<AccountType>().nullable()();
  TextColumn get mergedInto => text().nullable()();
  BoolColumn get isHidden => boolean().withDefault(const Constant(false))();
  IntColumn get creditLimitMinor => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {accountKey};
}

/// A single row that remembers how far the inbox has been imported.
class ImportStates extends Table {
  IntColumn get id => integer().withDefault(const Constant(0))();
  DateTimeColumn get importedUpTo => dateTime()();
  IntColumn get parserVersion => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(
  tables: [Transactions, MerchantCategories, BalanceReports, AccountSettings, ImportStates],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) => transaction(() async {
      if (from < 2) {
        await migrator.addColumn(transactions, transactions.ownCategory);
        await migrator.addColumn(transactions, transactions.wordingCategory);
        await migrator.createTable(merchantCategories);
      }
      if (from < 3) {
        await migrator.addColumn(transactions, transactions.bank);
        await migrator.addColumn(transactions, transactions.accountType);
        await migrator.addColumn(transactions, transactions.linkedCard);
        await migrator.addColumn(transactions, transactions.balanceMinor);
        await migrator.createTable(balanceReports);
        await migrator.createTable(accountSettings);
      }
      if (from < 4) {
        await migrator.addColumn(transactions, transactions.ownDuplicateOf);
      }
    }),
  );

  /// Everything except duplicates, newest first.
  Stream<List<SavedTransaction>> watchTransactions() => _withoutDuplicates().watch();
  Future<List<SavedTransaction>> currentTransactions() => _withoutDuplicates().get();

  Selectable<SavedTransaction> _withoutDuplicates() => select(transactions)
    ..where((t) => t.duplicateOf.isNull())
    ..orderBy([
      (t) => OrderingTerm.desc(t.occurredAt),
      (t) => OrderingTerm.desc(t.receivedAt),
      (t) => OrderingTerm.desc(t.id),
    ]);

  /// Can hold the balance that the first message left out.
  Stream<List<SavedTransaction>> watchDuplicates() =>
      (select(transactions)..where((t) => t.duplicateOf.isNotNull())).watch();

  Stream<List<BalanceReport>> watchBalanceReports() => select(balanceReports).watch();

  Stream<Map<String, AccountChoices>> watchAccountChoices() =>
      select(accountSettings).watch().map(_toChoices);

  static Map<String, AccountChoices> _toChoices(List<AccountSettingsRow> rows) => {
    for (final row in rows)
      row.accountKey: AccountChoices(
        name: row.name,
        type: row.type,
        mergedInto: row.mergedInto,
        isHidden: row.isHidden,
        creditLimitMinor: row.creditLimitMinor,
      ),
  };

  /// Changes only what [settings] contains.
  Future<void> saveAccountSettings(String accountKey, AccountSettingsCompanion settings) =>
      into(accountSettings)
          .insertOnConflictUpdate(settings.copyWith(accountKey: Value(accountKey)));

  /// Makes the accounts with these [keys] part of the account [into].
  Future<void> mergeAccounts(Iterable<String> keys, {required String into}) =>
      transaction(() async {
        for (final key in keys) {
          await saveAccountSettings(key, AccountSettingsCompanion(mergedInto: Value(into)));
        }
        // Two messages about one payment can now turn out to be about one account.
        await updateMatches();
      });

  Future<void> separateAccount(String key) => transaction(() async {
    await saveAccountSettings(key, const AccountSettingsCompanion(mergedInto: Value(null)));
    await updateMatches();
  });

  Future<SavedTransaction?> transactionById(int id) =>
      (select(transactions)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Including duplicates.
  Future<List<SavedTransaction>> transactionsFromSms(List<String> smsIds) =>
      (select(transactions)..where((t) => t.smsId.isIn(smsIds))).get();

  Future<List<SavedTransaction>> duplicatesOf(int id) =>
      (select(transactions)..where((t) => t.duplicateOf.equals(id))).get();

  /// Adds a cash entry, or changes the one with [id]. [description] says what it was for.
  Future<void> saveCashEntry({
    int? id,
    required int amountMinor,
    required Direction direction,
    required String? description,
    required DateTime occurredAt,
    Category? category,
  }) async {
    if (id != null) {
      await (update(transactions)..where((t) => _isCashEntry(t, id))).write(
        TransactionsCompanion(
          amountMinor: Value(amountMinor),
          direction: Value(direction),
          merchant: Value(description),
          occurredAt: Value(occurredAt),
          ownCategory: Value(category),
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
        ownCategory: Value(category),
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

  Stream<Map<String, Category>> watchMerchantCategories() =>
      select(merchantCategories).watch().map(_toCategories);
  Future<Map<String, Category>> currentMerchantCategories() async =>
      _toCategories(await select(merchantCategories).get());

  static Map<String, Category> _toCategories(List<MerchantCategory> rows) => {
    for (final row in rows) row.merchant: row.category,
  };

  /// Sets the category of one transaction, whatever its merchant's category is.
  Future<void> setOwnCategory(int id, Category category) => (update(
    transactions,
  )..where((t) => t.id.equals(id))).write(TransactionsCompanion(ownCategory: Value(category)));

  /// Sets the category of every past and future payment to the merchant with this [merchantKey].
  /// Payments with their own category keep it, except [transactionId].
  Future<void> setMerchantCategory(String merchantKey, Category category, {int? transactionId}) =>
      transaction(() async {
        await into(merchantCategories).insertOnConflictUpdate(
          MerchantCategoriesCompanion.insert(merchant: merchantKey, category: category),
        );
        if (transactionId != null) {
          // Changing no rows keeps watchTransactions from loading everything again.
          await (update(transactions)
                ..where((t) => t.id.equals(transactionId) & t.ownCategory.isNotNull()))
              .write(const TransactionsCompanion(ownCategory: Value(null)));
        }
      });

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

  /// [replaceAll] forgets the ones that an older parser saved.
  Future<void> saveBalanceReports(List<BalanceReportsCompanion> rows, {required bool replaceAll}) =>
      transaction(() async {
        if (replaceAll) await delete(balanceReports).go();
        await batch((batch) => batch.insertAllOnConflictUpdate(balanceReports, rows));
      });

  /// Makes [ids] duplicates of the transaction [into], together with their own duplicates.
  Future<void> mergeTransactions(Iterable<int> ids, {required int into}) => transaction(() async {
    await (update(transactions)
          ..where((t) => (t.id.isIn(ids) | t.duplicateOf.isIn(ids)) & t.id.equals(into).not()))
        .write(TransactionsCompanion(ownDuplicateOf: Value(into)));
    await updateMatches();
  });

  /// Makes a duplicate a transaction of its own again, whoever merged it.
  Future<void> separateTransaction(int id) => transaction(() async {
    await (update(
      transactions,
    )..where((t) => t.id.equals(id))).write(TransactionsCompanion(ownDuplicateOf: Value(id)));
    await updateMatches();
  });

  /// Works out duplicates, refunds and self-transfers for everything saved so far. Cash entries
  /// only count when the owner merged them, because an equal amount in an SMS is usually a different
  /// transaction.
  Future<void> updateMatches() => transaction(() async {
    final rows = await select(transactions).get();
    final choices = _toChoices(await select(accountSettings).get());
    final matches = await _match(rows, choices);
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

  /// Comparing many transactions would freeze the screen.
  static Future<Map<int, TransactionMatch>> _match(
    List<SavedTransaction> rows,
    Map<String, AccountChoices> choices,
  ) async => rows.length < 50
      ? _matchRows(rows, choices)
      : await Isolate.run(() => _matchRows(rows, choices));

  static Map<int, TransactionMatch> _matchRows(
    List<SavedTransaction> rows,
    Map<String, AccountChoices> choices,
  ) {
    final accountKeys = findAccounts(
      accountEvents(rows, const [], const []),
      choices,
    ).keyOfTransaction;
    final knownSenders = <String, bool>{};
    bool isKnown(String sender) =>
        knownSenders.putIfAbsent(sender, () => bankOfSender(sender) != null);
    return matchTransactions(
      [
        for (final row in rows)
          if (row.source != TransactionSource.manual || row.ownDuplicateOf != null)
            MatchCandidate(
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
              bank: row.bank,
              accountKey: accountKeys[row.id],
              accountType: row.accountType,
              balanceMinor: row.balanceMinor,
              isFromShop:
                  row.account == null &&
                  row.accountType == null &&
                  row.sender != null &&
                  row.bank == unknownBankName(row.sender!) &&
                  !isKnown(row.sender!),
            ),
      ],
      ownDuplicates: {for (final row in rows) row.id: ?row.ownDuplicateOf},
    );
  }
}
