import '../../data/app_database.dart';
import '../../parsing/accounts.dart';
import '../../parsing/banks.dart';
import '../../parsing/parsed_transaction.dart';

/// Turns saved rows into input for findAccounts. Cash entries have no account.
List<AccountEvent> accountEvents(
  List<SavedTransaction> transactions,
  List<SavedTransaction> duplicates,
  List<BalanceReport> reports,
) {
  final failedIds = {
    for (final t in transactions)
      if (t.kind == TransactionKind.failed) t.id,
  };
  final senderBanks = <String, String>{};
  // Rows whose message was deleted before the app saved banks only have the sender.
  String? bankOf(SavedTransaction t) =>
      t.bank ??
      (t.sender == null
          ? null
          : senderBanks.putIfAbsent(
              t.sender!,
              () => bankOfSender(t.sender!) ?? unknownBankName(t.sender!),
            ));

  return [
    for (final list in [transactions, duplicates])
      for (final t in list)
        if (t.source != TransactionSource.manual)
          AccountEvent(
            transactionId: t.id,
            duplicateOf: t.duplicateOf,
            receivedAt: t.receivedAt,
            inboxOrder: _inboxOrder(t.smsId),
            changeMinor: switch (t) {
              // Undoing a failed payment moves nothing either.
              _ when t.kind == TransactionKind.failed || failedIds.contains(t.relatedTo) => 0,
              _ when t.currency != 'INR' => null,
              _ => t.direction == Direction.credit ? t.amountMinor : -t.amountMinor,
            },
            details: AccountDetails(
              bank: bankOf(t),
              number: t.account,
              type: t.accountType,
              linkedCard: t.linkedCard,
              balanceMinor: t.balanceMinor,
            ),
          ),
    for (final report in reports)
      AccountEvent(
        receivedAt: report.receivedAt,
        inboxOrder: _inboxOrder(report.smsId),
        details: AccountDetails(
          bank: report.bank,
          number: report.account,
          type: report.accountType,
          linkedCard: report.linkedCard,
          balanceMinor: report.balanceMinor,
        ),
      ),
  ];
}

/// Android numbers messages as they are saved.
int _inboxOrder(String? smsId) => int.tryParse(smsId ?? '') ?? 0;
