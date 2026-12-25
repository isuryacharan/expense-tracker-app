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
Map<int, TransactionMatch> matchTransactions(Iterable<MatchCandidate> transactions) {
  final sorted = [...transactions]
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
    final unique = _removeDuplicates(group, matches);
    _matchTransfers(unique, matches);
    _matchRefunds(unique, matches);
  }
  return matches;
}

Duration _gap(MatchCandidate a, MatchCandidate b) => a.receivedAt.difference(b.receivedAt).abs();

bool _sameKnown(String? a, String? b) =>
    a != null && b != null && a.toLowerCase() == b.toLowerCase();

bool _conflict(String? a, String? b) =>
    a != null && b != null && a.toLowerCase() != b.toLowerCase();

/// Banks show 3 or 4 digits of the same account.
bool _sameAccount(String? a, String? b) =>
    a != null && b != null && (a.endsWith(b) || b.endsWith(a));

bool _accountConflict(String? a, String? b) => a != null && b != null && !_sameAccount(a, b);

List<MatchCandidate> _removeDuplicates(
  List<MatchCandidate> group,
  Map<int, TransactionMatch> matches,
) {
  final clusters = <List<MatchCandidate>>[];
  for (final transaction in group) {
    final cluster = clusters
        .where((cluster) => cluster.any((other) => _isDuplicate(other, transaction)))
        .firstOrNull;
    cluster == null ? clusters.add([transaction]) : cluster.add(transaction);
  }
  return [
    for (final cluster in clusters)
      () {
        // Keep the message with the most detail, or the earliest when they are equal.
        final kept = cluster.reduce((a, b) => _detail(b) > _detail(a) ? b : a);
        for (final other in cluster) {
          if (other != kept) matches[other.id] = TransactionMatch(duplicateOf: kept.id);
        }
        return kept;
      }(),
  ];
}

int _detail(MatchCandidate t) =>
    (t.merchant == null ? 0 : 4) + (t.account == null ? 0 : 2) + (t.reference == null ? 0 : 1);

bool _isDuplicate(MatchCandidate a, MatchCandidate b) {
  if (a.direction != b.direction) return false;
  if ((a.kind == TransactionKind.failed) != (b.kind == TransactionKind.failed)) return false;
  if (a.reference != null && b.reference != null) {
    return a.reference == b.reference && _gap(a, b) <= _referenceWindow;
  }
  return _sameAccount(a.account, b.account) &&
      !_conflict(a.merchant, b.merchant) &&
      a.template != null &&
      b.template != null &&
      a.template != b.template &&
      _gap(a, b) <= _duplicateWindow;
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
    !_sameAccount(debit.account, credit.account) &&
    _gap(debit, credit) <= _billWindow;

bool _looksLikeTransfer(MatchCandidate debit, MatchCandidate credit) {
  if (_conflict(debit.reference, credit.reference)) return false;
  if (_sameAccount(debit.account, credit.account)) return false;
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
      if (_accountConflict(t.account, refund.account)) return false;
      return _sameKnown(t.merchant, refund.merchant) || _sameAccount(t.account, refund.account);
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
