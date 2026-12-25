import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/app_database.dart';
import '../../data/sms_importer.dart';
import '../../parsing/transaction_sms.dart';
import '../../sms/sms_message.dart';
import '../../sms/sms_reader.dart';

/// The saved transactions, kept up to date with the SMS inbox.
class TransactionListController extends ChangeNotifier {
  TransactionListController(this._reader, AppDatabase database)
    : _importer = SmsImporter(_reader, database) {
    _saved = database.watchTransactions().listen((rows) {
      transactions = rows;
      notifyListeners();
    });
    _incoming = _reader.incoming.listen(_importIncoming);
    unawaited(refresh());
  }

  final SmsReader _reader;
  final SmsImporter _importer;
  late final StreamSubscription<List<SavedTransaction>> _saved;
  late final StreamSubscription<SmsMessage> _incoming;
  bool _disposed = false;

  /// Null until the database has answered.
  List<SavedTransaction>? transactions;

  /// True until the first import of this session ends.
  bool isFirstImport = true;
  bool importFailed = false;

  Future<void> refresh() async {
    try {
      await _importer.import();
      importFailed = false;
    } on Exception {
      importFailed = true;
    }
    if (_disposed) return;
    isFirstImport = false;
    notifyListeners();
  }

  /// Android tells us about a message before the SMS app has saved it, so wait for the inbox copy.
  Future<void> _importIncoming(SmsMessage sms) async {
    if (!isLikelyTransactionSms(sms.sender, sms.body)) return;
    for (final milliseconds in const [300, 700, 1500, 3000]) {
      await Future<void>.delayed(Duration(milliseconds: milliseconds));
      if (_disposed) return;
      try {
        final latest = await _reader.getMessages(limit: 10, offset: 0);
        if (latest.any((saved) => saved.body == sms.body)) break;
      } on Exception {
        break; // The refresh below reports the problem.
      }
    }
    if (!_disposed) await refresh();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_saved.cancel());
    unawaited(_incoming.cancel());
    super.dispose();
  }
}
