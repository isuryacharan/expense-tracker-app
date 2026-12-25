import '../../data/app_database.dart';
import '../../parsing/categorise.dart';
import '../../parsing/parsed_transaction.dart';

/// For example "₹1,23,456.50", "₹500" or "USD 12.99". Leaves out ".00".
String formatMoney(int minor, String currency) {
  final whole = (minor ~/ 100).toString();
  final fraction = minor % 100 == 0 ? '' : '.${(minor % 100).toString().padLeft(2, '0')}';
  final isRupees = currency == 'INR';
  // Indian grouping: the last three digits, then pairs.
  final separator = RegExp(isRupees ? r'(?<=\d)(?=(\d\d)*\d{3}$)' : r'(?<=\d)(?=(\d{3})+$)');
  final amount = '${whole.replaceAll(separator, ',')}$fraction';
  return isRupees ? '₹$amount' : '$currency $amount';
}

/// Like [formatMoney], with a minus sign for a negative total.
String formatTotal(int minor, [String currency = 'INR']) =>
    '${minor < 0 ? '−' : ''}${formatMoney(minor.abs(), currency)}';

/// Whole rupees, for places where the exact amount is a tap away.
String formatRounded(int minor) => formatTotal((minor / 100).round() * 100);

/// For example "₹950", "₹12k" or "₹1.2L".
String formatCompact(int minor) {
  final rupees = (minor.abs() / 100).round();
  final amount = switch (rupees) {
    < 1000 => '$rupees',
    < 99500 => '${(rupees / 1000).round()}k',
    < 9950000 => '${_oneDecimal(rupees / 100000)}L',
    _ => '${_oneDecimal(rupees / 10000000)}Cr',
  };
  return '${minor < 0 ? '−' : ''}₹$amount';
}

String _oneDecimal(double number) =>
    number.toStringAsFixed(number < 10 ? 1 : 0).replaceAll(RegExp(r'\.0$'), '');

/// For example "January", or "January 2025" when it isn't this year.
String monthTitle(DateTime month, DateTime now) =>
    '${_longMonths[month.month - 1]}${month.year == now.year ? '' : ' ${month.year}'}';

/// "Today", "Yesterday", or a date such as "5 Jan 2026".
String formatDay(DateTime day, DateTime now) => switch (DateTime(
  now.year,
  now.month,
  now.day,
).difference(DateTime(day.year, day.month, day.day))) {
  Duration(inHours: 0) => 'Today',
  Duration(inHours: > 0 && < 26) => 'Yesterday',
  _ => formatDate(day),
};

/// For example "Jan".
String shortMonth(DateTime month) => _months[month.month - 1];

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

const _longMonths = [
  'January', 'February', 'March', 'April', 'May', 'June', //
  'July', 'August', 'September', 'October', 'November', 'December',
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

  /// Money in has a plus. Payments have no sign, because most rows are payments.
  String get signedAmount {
    final sign = isFailed || direction == Direction.debit ? '' : '+';
    return '$sign${formatMoney(amountMinor, currency)}';
  }
}
