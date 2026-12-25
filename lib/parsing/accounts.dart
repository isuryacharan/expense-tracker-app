import 'banks.dart';
import 'parsed_transaction.dart';

/// What one message says about an account.
class AccountEvent {
  const AccountEvent({
    this.transactionId,
    this.duplicateOf,
    required this.details,
    required this.receivedAt,
    this.changeMinor = 0,
  });

  /// Null for a message that only reports a balance.
  final int? transactionId;
  final int? duplicateOf;
  final AccountDetails details;
  final DateTime receivedAt;

  /// Paise that went into the account, negative when they left. Null when the amount is unknown,
  /// such as a payment in another currency.
  final int? changeMinor;
}

/// What the owner decided about an account.
class AccountChoices {
  const AccountChoices({
    this.name,
    this.type,
    this.mergedInto,
    this.isHidden = false,
    this.creditLimitMinor,
  });

  final String? name;
  final AccountType? type;

  /// Key of the account that this one is part of, such as a debit card's savings account.
  final String? mergedInto;
  final bool isHidden;
  final int? creditLimitMinor;
}

class AccountBalance {
  const AccountBalance({
    required this.reportedMinor,
    required this.reportedAt,
    required this.minor,
    required this.laterPayments,
  });

  final int reportedMinor;
  final DateTime reportedAt;

  /// [reportedMinor] with the later payments. For a credit card, the available limit.
  final int minor;

  /// Payments since the report, whose messages didn't mention a balance.
  final int laterPayments;

  bool get isEstimated => laterPayments > 0;
}

class Account {
  const Account({
    required this.key,
    required this.label,
    required this.type,
    required this.balance,
    required this.creditLimitMinor,
    required this.isHidden,
    required this.merged,
  });

  final String key;

  /// The owner's name for it, or the bank and the last digits.
  final String label;

  /// Null when no message made it clear.
  final AccountType? type;
  final AccountBalance? balance;
  final int? creditLimitMinor;
  final bool isHidden;

  /// Keys and labels of the accounts that the owner merged into this one.
  final Map<String, String> merged;

  /// What is owed on a credit card. Null until the owner enters its total limit.
  int? get owedMinor {
    final limit = creditLimitMinor;
    final available = balance?.minor;
    return type != AccountType.creditCard || limit == null || available == null
        ? null
        : limit - available;
  }
}

typedef AccountOverview = ({List<Account> accounts, Map<int, String> keyOfTransaction});

String _keyOf(String bank, String? number) => '$bank|${number ?? ''}';

String _labelOf(String key) {
  final [bank, number] = key.split('|');
  return number.isEmpty ? bank : '$bank •• $number';
}

/// Works out the owner's accounts from every message, including duplicates. The order of [events]
/// only matters when two messages arrived in the same second: the later one comes first.
AccountOverview findAccounts(List<AccountEvent> events, Map<String, AccountChoices> choices) {
  // One entry for each different bank and number.
  final seen = <String, AccountDetails>{};
  final typeCounts = <String, Map<AccountType, int>>{};
  final linkedCards = <String, String>{};
  final eventKeys = <String?>[];
  for (final AccountEvent(:details) in events) {
    final bank = details.bank;
    if (bank == null || (details.number == null && details.type != AccountType.wallet)) {
      eventKeys.add(null);
      continue;
    }
    final key = _keyOf(bank, details.number);
    eventKeys.add(key);
    seen[key] = details;
    if (details.type case final type?) {
      (typeCounts[key] ??= {}).update(type, (count) => count + 1, ifAbsent: () => 1);
    }
    if (details.linkedCard case final card?) linkedCards[_keyOf(bank, card)] = key;
  }
  AccountType? likelyType(String key) {
    final counts = typeCounts[key]?.entries;
    return counts?.reduce((a, b) => b.value > a.value ? b : a).key;
  }

  // Different keys can be the same account. Each key leads to its main one.
  final parents = <String, String>{};
  String mainOf(String key) {
    var main = key;
    while (parents[main] != null) {
      main = parents[main]!;
    }
    return main;
  }

  void join(String key, String into) {
    final (from, to) = (mainOf(key), mainOf(into));
    if (from != to) parents[from] = to;
  }

  for (final MapEntry(:key, value: details) in seen.entries) {
    final number = details.number;
    if (number == null || details.type == AccountType.wallet) continue;
    final fromApp = isPaymentApp(details.bank!);
    final same = [
      for (final MapEntry(key: otherKey, value: other) in seen.entries)
        if (otherKey != key &&
            other.number != null &&
            other.type != AccountType.wallet &&
            // An app that doesn't name the bank, or a message that shows 3 digits instead of 4.
            (fromApp
                ? !isPaymentApp(other.bank!) && other.number == number
                : other.bank == details.bank &&
                      other.number!.length > number.length &&
                      other.number!.endsWith(number)))
          otherKey,
    ];
    if (same.length == 1) join(key, same.single);
  }
  for (final MapEntry(key: card, value: account) in linkedCards.entries) {
    if (likelyType(card) != AccountType.creditCard) join(card, account);
  }

  // Digits can change when a longer number turns up, so choices also count under the old key.
  final choicesOf = <String, AccountChoices>{};
  for (final MapEntry(:key, :value) in choices.entries) {
    final main = mainOf(key);
    if (key == main || !choicesOf.containsKey(main)) choicesOf[main] = value;
  }
  final merged = <String, Map<String, String>>{};
  for (final MapEntry(:key, value: choice) in choices.entries) {
    final into = choice.mergedInto;
    if (into != null && seen.containsKey(key) && seen.containsKey(mainOf(into))) join(key, into);
  }
  for (final MapEntry(:key, value: choice) in choices.entries) {
    if (choice.mergedInto != null && mainOf(key) != key) {
      (merged[mainOf(key)] ??= {})[key] = choice.name ?? _labelOf(key);
    }
  }

  final eventsOf = <String, List<AccountEvent>>{};
  final keyOfTransaction = <int, String>{};
  for (final (index, event) in events.indexed) {
    final key = eventKeys[index];
    if (key == null) continue;
    final main = mainOf(key);
    (eventsOf[main] ??= []).add(event);
    if (event.transactionId case final id?) keyOfTransaction[id] = main;
  }

  final accounts = [
    for (final MapEntry(:key, value: accountEvents) in eventsOf.entries)
      Account(
        key: key,
        label: choicesOf[key]?.name ?? _labelOf(key),
        type:
            choicesOf[key]?.type ??
            likelyType(key) ??
            seen.keys.where((other) => mainOf(other) == key).map(likelyType).nonNulls.firstOrNull,
        balance: _findBalance(accountEvents),
        creditLimitMinor: choicesOf[key]?.creditLimitMinor,
        isHidden: choicesOf[key]?.isHidden ?? false,
        merged: merged[key] ?? const {},
      ),
  ]..sort((a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()));
  return (accounts: accounts, keyOfTransaction: keyOfTransaction);
}

/// The newest reported balance, with the payments that came after it.
AccountBalance? _findBalance(List<AccountEvent> events) {
  AccountEvent? report;
  var reportIndex = -1;
  for (final (index, event) in events.indexed) {
    if (event.details.balanceMinor == null) continue;
    if (report == null || event.receivedAt.isAfter(report.receivedAt)) {
      report = event;
      reportIndex = index;
    }
  }
  if (report == null) return null;

  var minor = report.details.balanceMinor!;
  var laterPayments = 0;
  // A second message about the reported payment must not count it again.
  final reported = report.duplicateOf ?? report.transactionId;
  for (final (index, event) in events.indexed) {
    if (event.transactionId == null || event.duplicateOf != null) continue;
    if (reported != null && event.transactionId == reported) continue;
    final isLater =
        event.receivedAt.isAfter(report.receivedAt) ||
        (event.receivedAt == report.receivedAt && index < reportIndex);
    if (!isLater || event.changeMinor == 0) continue;
    minor += event.changeMinor ?? 0;
    laterPayments++;
  }
  return AccountBalance(
    reportedMinor: report.details.balanceMinor!,
    reportedAt: report.receivedAt,
    minor: minor,
    laterPayments: laterPayments,
  );
}
