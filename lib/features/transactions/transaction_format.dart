import '../../data/app_database.dart';
import '../../parsing/categorise.dart';
import '../../parsing/parsed_transaction.dart';

/// For example "₹1,23,456.50" or "USD 12.99".
String formatMoney(int minor, String currency) {
  final whole = (minor ~/ 100).toString();
  final fraction = (minor % 100).toString().padLeft(2, '0');
  final isRupees = currency == 'INR';
  // Indian grouping: the last three digits, then pairs.
  final separator = RegExp(isRupees ? r'(?<=\d)(?=(\d\d)*\d{3}$)' : r'(?<=\d)(?=(\d{3})+$)');
  final amount = '${whole.replaceAll(separator, ',')}.$fraction';
  return isRupees ? '₹$amount' : '$currency $amount';
}

/// Like [formatMoney], with a minus sign for a negative total.
String formatTotal(int minor, [String currency = 'INR']) =>
    '${minor < 0 ? '−' : ''}${formatMoney(minor.abs(), currency)}';

/// For example "Jan".
String shortMonth(DateTime month) => _months[month.month - 1];

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// For example "5 Jan 2026".
String formatDate(DateTime time) => '${time.day} ${_months[time.month - 1]} ${time.year}';

/// For example "5 Jan 2026, 3:04 pm".
String formatDateTime(DateTime time) {
  final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final minute = time.minute.toString().padLeft(2, '0');
  return '${formatDate(time)}, $hour:$minute ${time.hour < 12 ? 'am' : 'pm'}';
}

extension TransactionLabels on SavedTransaction {
  bool get needsCategory => isSpending(direction, kind, isSelfTransfer: isSelfTransfer);
  bool get isCashEntry => source == TransactionSource.manual;
  bool get isTransfer => isSelfTransfer || kind == TransactionKind.transfer;
  bool get isFailed => kind == TransactionKind.failed;

  String get title =>
      merchant ??
      switch (kind) {
        _ when isCashEntry => 'Cash',
        _ when isTransfer => 'Own transfer',
        TransactionKind.cashWithdrawal => 'Cash withdrawal',
        _ => sender ?? 'Unknown',
      };

  String get kindLabel => switch (kind) {
    _ when isCashEntry => direction == Direction.debit ? 'Cash paid' : 'Cash received',
    _ when isTransfer => 'Transfer',
    TransactionKind.refund => 'Refund',
    TransactionKind.failed => 'Failed',
    TransactionKind.reversal => 'Reversal',
    TransactionKind.cashWithdrawal => 'Cash withdrawal',
    _ => direction == Direction.debit ? 'Paid' : 'Received',
  };

  /// Money in has a plus. Failed payments have no sign, because nothing moved.
  String get signedAmount {
    final sign = isFailed ? '' : (direction == Direction.debit ? '−' : '+');
    return '$sign${formatMoney(amountMinor, currency)}';
  }
}
