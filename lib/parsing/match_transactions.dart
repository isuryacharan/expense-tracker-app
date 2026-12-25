import 'parsed_transaction.dart';

/// The parts of a saved transaction that matching needs.
class MatchCandidate {
  const MatchCandidate({
    required this.id,
    required this.amountMinor,
    required this.currency,
    required this.direction,
    required this.kind,
    required this.merchant,
    required this.account,
    required this.reference,
    required this.receivedAt,
    required this.template,
    this.bank,
    this.accountKey,
    this.accountType,
    this.balanceMinor,
    this.isFromShop = false,
  });

  final int id;
  final int amountMinor;
  final String currency;
  final Direction direction;
  final TransactionKind kind;
  final String? merchant;
  final String? account;
  final String? reference;
  final DateTime receivedAt;

  /// From [messageTemplate]. Null when the transaction didn't come from a message.
  final String? template;
  final String? bank;

  /// From findAccounts, so numbers that the owner merged count as one account.
  final String? accountKey;
  final AccountType? accountType;
  final int? balanceMinor;

  /// A shop or biller that confirms a payment, instead of a bank or payment app.
  final bool isFromShop;
}

class TransactionMatch {
  const TransactionMatch({this.duplicateOf, this.relatedTo, this.isSelfTransfer = false});

  /// The transaction that this one repeats.
  final int? duplicateOf;

  /// The original payment of a refund or reversal, or the other half of a self-transfer.
  final int? relatedTo;
  final bool isSelfTransfer;
}

const _duplicateWindow = Duration(minutes: 10);
const _shopWindow = Duration(minutes: 30);
const _sameBalanceWindow = Duration(hours: 1);
const _referenceWindow = Duration(days: 7);
const _transferWindow = Duration(minutes: 30);
const _billWindow = Duration(days: 3);
const _refundWindow = Duration(days: 90);

/// The wording of a message without its numbers, as a short code. Two alerts with the same template
/// are two transactions. Two different templates can describe the same one. The text can't be
/// recovered from the code.
String messageTemplate(String body) {
  final wording = body.toLowerCase().replaceAll(RegExp(r'[\d\s]+'), ' ');
  // FNV-1a, 32 bit.
  var hash = 0x811c9dc5;
  for (final unit in wording.codeUnits) {
    hash = ((hash ^ unit) * 0x01000193) & 0xffffffff;
  }
  return hash.toRadixString(16);
}

/// Finds duplicates, refunds and self-transfers. Returns only the transactions that matched.
///
/// [ownDuplicates] are the owner's decisions, which always win: the id of a transaction with the id
/// of the one that it repeats, or with its own id when it repeats nothing.
Map<int, TransactionMatch> matchTransactions(
  Iterable<MatchCandidate> transactions, {
  Map<int, int> ownDuplicates = const {},
}) {
  final ids = {for (final transaction in transactions) transaction.id};
  final merged = {
    for (final MapEntry(key: id, value: kept) in ownDuplicates.entries)
      // The kept message can disappear when a newer parser rejects it.
      if (kept != id && ids.contains(kept)) id: kept,
  };
  final separate = {
    for (final MapEntry(key: id, value: kept) in ownDuplicates.entries)
      if (kept == id) id,
  };
  final kept = merged.values.toSet();
  final sorted = transactions.where((t) => !merged.containsKey(t.id)).toList()
    ..sort((a, b) {
      final byTime = a.receivedAt.compareTo(b.receivedAt);
      return byTime != 0 ? byTime : a.id.compareTo(b.id);
    });
  // Only equal amounts can match, so large inboxes stay fast.
  final byAmount = <(String, int), List<MatchCandidate>>{};
  for (final transaction in sorted) {
    (byAmount[(transaction.currency, transaction.amountMinor)] ??= []).add(transaction);
  }

  final matches = <int, TransactionMatch>{};
  for (final group in byAmount.values) {
    if (group.length < 2) continue;
    final unique = [
      ...group.where((t) => separate.contains(t.id)),
      ..._removeDuplicates(group.where((t) => !separate.contains(t.id)).toList(), matches, kept),
    ];
    _matchTransfers(unique, matches);
    _matchRefunds(unique, matches);
  }
  for (final id in merged.keys) {
    // The kept one can itself repeat another message.
    var target = merged[id]!;
    final visited = {id};
    while (visited.add(target)) {
      final next = merged[target] ?? matches[target]?.duplicateOf;
      if (next == null) break;
      target = next;
    }
    if (target != id) matches[id] = TransactionMatch(duplicateOf: target);
  }
  return matches;
}

Duration _gap(MatchCandidate a, MatchCandidate b) => a.receivedAt.difference(b.receivedAt).abs();

bool _sameKnown(String? a, String? b) =>
    a != null && b != null && a.toLowerCase() == b.toLowerCase();

bool _conflict(String? a, String? b) =>
    a != null && b != null && a.toLowerCase() != b.toLowerCase();

bool _sameAccount(MatchCandidate a, MatchCandidate b) {
  if (a.accountKey != null && a.accountKey == b.accountKey) return true;
  final (first, second) = (a.account, b.account);
  // Banks show 3 or 4 digits of the same account.
  return first != null && second != null && (first.endsWith(second) || second.endsWith(first));
}

bool _accountConflict(MatchCandidate a, MatchCandidate b) =>
    a.account != null && b.account != null && !_sameAccount(a, b);

List<MatchCandidate> _removeDuplicates(
  List<MatchCandidate> group,
  Map<int, TransactionMatch> matches,
  Set<int> keptByOwner,
) {
  final clusters = <List<MatchCandidate>>[];
  for (final transaction in group) {
    final cluster = clusters
        .where(
          (cluster) =>
              cluster.any((other) => _sameReference(other, transaction)) ||
              cluster.any((other) => _isDuplicate(other, transaction)) &&
                  !cluster.any((other) => _isDifferent(other, transaction)),
        )
        .firstOrNull;
    cluster == null ? clusters.add([transaction]) : cluster.add(transaction);
  }
  return [
    for (final cluster in clusters)
      () {
        // Keep the owner's choice, then the message with the most detail, then the earliest.
        int rank(MatchCandidate t) => _detail(t) + (keptByOwner.contains(t.id) ? 100 : 0);
        final kept = cluster.reduce((a, b) => rank(b) > rank(a) ? b : a);
        for (final other in cluster) {
          if (other != kept) matches[other.id] = TransactionMatch(duplicateOf: kept.id);
        }
        return kept;
      }(),
  ];
}

/// A name says more than a UPI id.
int _detail(MatchCandidate t) =>
    (t.merchant == null ? 0 : (t.merchant!.contains('@') ? 6 : 8)) +
    (t.account == null ? 0 : 4) +
    (t.reference == null ? 0 : 2) +
    (t.balanceMinor == null ? 0 : 1);

/// Money that moved the other way, or not at all, is another transaction whatever else matches.
bool _sameMovement(MatchCandidate a, MatchCandidate b) =>
    a.direction == b.direction &&
    (a.kind == TransactionKind.failed) == (b.kind == TransactionKind.failed);

bool _sameReference(MatchCandidate a, MatchCandidate b) =>
    _sameMovement(a, b) && _sameKnown(a.reference, b.reference) && _gap(a, b) <= _referenceWindow;

/// An account can't have the same balance after two payments, unless money came in between.
bool _sameBalance(MatchCandidate a, MatchCandidate b) =>
    a.balanceMinor != null && a.balanceMinor == b.balanceMinor && _sameAccount(a, b);

/// Something in the messages says that these are two transactions.
bool _isDifferent(MatchCandidate a, MatchCandidate b) {
  if (!_sameMovement(a, b)) return true;
  if (_sameReference(a, b)) return false;
  if (_referenceConflict(a.reference, b.reference)) return true;
  if (_sameBalance(a, b)) return false;
  final bothBalances = a.balanceMinor != null && b.balanceMinor != null;
  if (bothBalances && _sameAccount(a, b)) return true;
  // One alert is sent once for each transaction.
  if (a.template == null || b.template == null || a.template == b.template) return true;
  final merchants = _compareMerchants(a.merchant, b.merchant);
  if (merchants == _Match.no && !a.isFromShop && !b.isFromShop) return true;
  return _accountConflict(a, b) && !(merchants == _Match.yes && _canBeCardAndAccount(a, b));
}

bool _isDuplicate(MatchCandidate a, MatchCandidate b) {
  final gap = _gap(a, b);
  // Checked first, because an amount can repeat hundreds of times.
  if (gap > _sameBalanceWindow || _isDifferent(a, b)) return false;
  if (_sameBalance(a, b)) return gap <= _sameBalanceWindow;
  if (a.isFromShop != b.isFromShop) return gap <= _shopWindow;
  final hasProof = _sameAccount(a, b) || _compareMerchants(a.merchant, b.merchant) == _Match.yes;
  return hasProof && gap <= _duplicateWindow;
}

/// A bank can report one payment for the debit card and again for its account.
bool _canBeCardAndAccount(MatchCandidate a, MatchCandidate b) =>
    a.bank != null &&
    a.bank == b.bank &&
    a.accountType != AccountType.creditCard &&
    b.accountType != AccountType.creditCard;

/// Banks and apps can each have their own reference for one payment, so only references that look
/// alike can prove that there were two.
bool _referenceConflict(String? a, String? b) {
  if (!_conflict(a, b)) return false;
  String shape(String reference) =>
      reference.replaceAll(RegExp('[A-Za-z]'), 'A').replaceAll(RegExp(r'\d'), '0');
  return shape(a!) == shape(b!);
}

enum _Match { yes, no, unclear }

_Match _compareMerchants(String? a, String? b) {
  if (a == null || b == null) return _Match.unclear;
  String simple(String name) =>
      name.split('@').first.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');
  final (first, second) = (simple(a), simple(b));
  if (first == second) return _Match.yes;
  final (short, long) = first.length < second.length ? (first, second) : (second, first);
  // "DEMO STOR" and "DEMO STORE PVT LTD".
  if (short.length >= 4 && long.contains(short)) return _Match.yes;
  // A UPI id such as 9800000000@bank doesn't have to look like the name.
  if (a.contains('@') != b.contains('@')) return _Match.unclear;
  // "SWIGGY BANGALORE" and "SWIGGY LIMITED".
  return short.length >= 5 && long.startsWith(short.substring(0, 5)) ? _Match.unclear : _Match.no;
}

bool _canTransfer(MatchCandidate t) =>
    t.kind == TransactionKind.payment || t.kind == TransactionKind.transfer;

void _matchTransfers(List<MatchCandidate> group, Map<int, TransactionMatch> matches) {
  final debits = group.where((t) => t.direction == Direction.debit && _canTransfer(t)).toList();
  final credits = group.where((t) => t.direction == Direction.credit && _canTransfer(t)).toList();
  // References are certain, so they go first.
  for (final isPair in [_hasSameReference, _looksLikeTransfer]) {
    for (final credit in [...credits]) {
      final possible = debits.where((debit) => isPair(debit, credit)).toList();
      if (possible.length != 1) continue;
      final debit = possible.single;
      if (credits.where((other) => isPair(debit, other)).length != 1) continue;
      matches[debit.id] = TransactionMatch(relatedTo: credit.id, isSelfTransfer: true);
      matches[credit.id] = TransactionMatch(relatedTo: debit.id, isSelfTransfer: true);
      debits.remove(debit);
      credits.remove(credit);
    }
  }
}

bool _hasSameReference(MatchCandidate debit, MatchCandidate credit) =>
    _sameKnown(debit.reference, credit.reference) &&
    !_sameAccount(debit, credit) &&
    _gap(debit, credit) <= _billWindow;

bool _looksLikeTransfer(MatchCandidate debit, MatchCandidate credit) {
  if (_conflict(debit.reference, credit.reference)) return false;
  if (_sameAccount(debit, credit)) return false;
  // Card bills and wallet top-ups can take days to arrive.
  if (credit.kind == TransactionKind.transfer) return _gap(debit, credit) <= _billWindow;
  return debit.account != null && credit.account != null && _gap(debit, credit) <= _transferWindow;
}

void _matchRefunds(List<MatchCandidate> group, Map<int, TransactionMatch> matches) {
  final used = <int>{};
  for (final refund in group) {
    if (refund.kind != TransactionKind.refund && refund.kind != TransactionKind.reversal) continue;
    final earlier = group.where(
      (t) =>
          t.direction == Direction.debit &&
          !used.contains(t.id) &&
          !matches.containsKey(t.id) &&
          !t.receivedAt.isAfter(refund.receivedAt) &&
          _gap(t, refund) <= _refundWindow,
    );
    final sameReference = earlier.where((t) => _sameKnown(t.reference, refund.reference)).toList();
    final similar = earlier.where((t) {
      if (_conflict(t.merchant, refund.merchant)) return false;
      if (_accountConflict(t, refund)) return false;
      return _sameKnown(t.merchant, refund.merchant) || _sameAccount(t, refund);
    }).toList();
    // Leave it unlinked when more than one payment could be the original.
    final original = sameReference.length == 1
        ? sameReference.single
        : (similar.length == 1 ? similar.single : null);
    if (original == null) continue;
    used.add(original.id);
    matches[refund.id] = TransactionMatch(relatedTo: original.id);
  }
}
